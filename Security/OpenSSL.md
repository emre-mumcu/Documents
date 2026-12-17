# OpenSSL

OpenSSL is among the most popular cryptography libraries and command line tools. It is most commonly used to implement the Transport Layer Security (TLS) protocol, which ensures secure communication between computers. SSL, its predecessor, is obsolete, but many people still refer to both protocols as "SSL".

Simplified, a TLS connection is established as follows:

1. The client connects and announces the protocol versions and cipher suites it supports; the server chooses the most secure common option.
2. The server sends its certificate, which contains the server's public key and is signed by a certificate authority (CA). The client verifies the certificate chain and the host name.
3. Client and server perform a key exchange (usually ephemeral Diffie-Hellman, ECDHE) authenticated with the server's private key, and both derive the same symmetric session keys.
4. Application data is encrypted with a symmetric cipher (e.g., AES-GCM). See also [Encryption & Decryption](Cryptography.md).

Common abbreviations:

* CA: Certificate Authority
* CSR: Certificate Signing Request
* DER: Distinguished Encoding Rules (binary encoding)
* PEM: Privacy Enhanced Mail (Base64 encoding with `-----BEGIN ...-----` headers)
* PKCS: Public-Key Cryptography Standards (PKCS#12 = `.p12` / `.pfx` container)
* SHA: Secure Hash Algorithm
* SSL: Secure Sockets Layer
* TLS: Transport Layer Security

## Part 1 - Getting Started

Display the OpenSSL version:

```bash
openssl version -a
```

Encrypt the text "Hello World!" with AES-256 in CBC mode, using a key derived from a password:

```bash
echo "Hello World!" > plain.txt
openssl enc -aes-256-cbc -pbkdf2 -salt -in plain.txt -out encrypted.bin
```

You'll be prompted for a password from which the 256-bit key is derived (`-pbkdf2` uses a proper key derivation function; without it OpenSSL 3 warns about a deprecated key derivation). Decrypt:

```bash
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -pass pass:example   # password on the command line (insecure)
```

## Part 2 - Public and Private Keys

Generate an RSA private key (2048 bits minimum, 3072/4096 for long-term use; 1024-bit keys are insecure):

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out key.pem
# older syntax:
openssl genrsa -out key.pem 2048

# Elliptic curve keys are smaller and faster
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out ec-key.pem
openssl genpkey -algorithm ED25519 -out ed25519-key.pem
```

The file `key.pem` contains the private key (from which the public key can be derived), encoded in PEM format:

```bash
cat key.pem
openssl rsa -in key.pem -text -noout   # modulus, exponents, primes
```

`-noout` prevents printing the Base64 encoded key, so only the decoded numbers are shown. The public exponent is usually 65537.

Encrypt (password-protect) the private key:

```bash
openssl rsa -in key.pem -aes256 -out enc-key.pem
```

Extract the public key:

```bash
openssl rsa -in key.pem -pubout -out pub-key.pem
# or for any key type:
openssl pkey -in key.pem -pubout -out pub-key.pem
```

Encrypt a small file with the public key and decrypt it with the private key:

```bash
openssl pkeyutl -encrypt -pubin -inkey pub-key.pem -in secret.txt -out secret.enc
openssl pkeyutl -decrypt -inkey key.pem -in secret.enc -out secret.txt
```

RSA can only encrypt data smaller than the key size (e.g., max. 245 bytes for a 2048-bit key with PKCS#1 v1.5 padding, less with OAEP). Use `-pubin` when the key file contains only the public key. To encrypt large files, encrypt the file with AES and the AES key with RSA (hybrid encryption).

## Part 3 - Digital Signatures

Signing a large file directly with a public key algorithm is inefficient, so the digest (hash) of the data is signed. `openssl dgst` does both steps:

```bash
# Sign with the private key
openssl dgst -sha256 -sign key.pem -out signature.bin input_file

# Verify with the public key
openssl dgst -sha256 -verify pub-key.pem -signature signature.bin input_file
# Verified OK
```

Only computing a digest:

```bash
openssl dgst -sha256 input_file
sha256sum input_file          # Linux coreutils
```

## Part 4 - Certificate Signing Requests

Before you can get a TLS certificate from a certificate authority (CA), you must generate a certificate signing request (CSR). A CSR includes a public key and extra information (subject) that is inserted into the certificate when it is signed.

The subject's **Common Name (CN)** is the fully qualified domain name of the host. Modern browsers only check the **Subject Alternative Name (SAN)** extension, so add the host names there as well.

Create a new 2048-bit private key and a CSR (e.g., for an Apache or Nginx web server):

```bash
openssl req -newkey rsa:2048 -nodes -sha256 -keyout domain.key -out domain.csr

# Non-interactive with subject and SAN
openssl req -newkey rsa:2048 -nodes -sha256 -keyout domain.key -out domain.csr \
  -subj "/C=US/O=Example/CN=www.example.com" \
  -addext "subjectAltName=DNS:www.example.com,DNS:example.com"
```

`-newkey rsa:2048` creates a 2048-bit RSA key and `-nodes` ("no DES") leaves the private key unencrypted (no passphrase; in OpenSSL 3 also `-noenc`).

Create a CSR for an existing private key:

```bash
openssl req -key domain.key -new -out domain.csr
```

Create a CSR from an existing certificate and its private key (e.g., to renew a certificate when the original CSR is lost):

```bash
openssl x509 -in domain.crt -signkey domain.key -x509toreq -out domain.csr
```

## Part 5 - Self-Signed Certificates

Self-signed certificates are signed with their own private key. They encrypt data just as well as CA-signed certificates, but browsers show a warning because no trusted third party vouches for the identity. Use them only for development or internal, non-public servers (or create your own CA and import it into the clients' trust stores).

Create a private key and a self-signed certificate valid for one year:

```bash
openssl req -x509 -newkey rsa:2048 -sha256 -nodes -keyout domain.key -out domain.crt -days 365
```

Non-interactive, 10 years, with SAN:

```bash
openssl req -x509 -newkey rsa:4096 -sha256 -nodes -days 3650 \
  -keyout key.pem -out certificate.pem \
  -subj "/C=US/ST=State/L=City/O=Example/OU=IT/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
```

Self-signed certificate for an existing private key:

```bash
openssl req -key domain.key -new -x509 -days 365 -out domain.crt
```

Sign a CSR with a private key (self-signed) or with your own CA:

```bash
openssl x509 -req -in domain.csr -signkey domain.key -out domain.crt -days 365
openssl x509 -req -in domain.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out domain.crt -days 365 -sha256
```

For ASP.NET Core development certificates see [DevCerts](../Dotnet/DevCerts.md).

## Part 6 - Viewing and Verifying Certificates

```bash
# CSR content
openssl req -text -noout -verify -in domain.csr

# Certificate content
openssl x509 -text -noout -in domain.crt
openssl x509 -noout -subject -issuer -dates -in domain.crt

# Verify that a certificate was signed by a specific CA
openssl verify -verbose -CAfile ca.crt domain.crt

# Check that a private key matches a certificate (the hashes must be equal)
openssl x509 -noout -pubkey -in domain.crt | openssl sha256
openssl pkey -pubout -in domain.key | openssl sha256

# Show the certificate chain of a remote server
openssl s_client -connect example.com:443 -servername example.com -showcerts
```

## Part 7 - Converting Formats (PKCS#12 / PFX, DER)

```bash
# PEM key + certificate → PKCS#12 (.p12 / .pfx, same format)
openssl pkcs12 -export -inkey key.pem -in certificate.pem -out certificate.pfx
openssl pkcs12 -export -inkey key.pem -in certificate.pem -certfile ca.crt -out certificate.pfx   # include the chain

# Show PKCS#12 info
openssl pkcs12 -in certificate.pfx -noout -info

# PKCS#12 → PEM
openssl pkcs12 -in certificate.pfx -nodes -out all.pem

# PEM ↔ DER
openssl x509 -in certificate.pem -outform der -out certificate.der
openssl x509 -in certificate.der -inform der -out certificate.pem
```

> OpenSSL 3 uses AES-256 for PKCS#12 by default. Very old software (e.g., Windows Server 2016, older Java) may need `-legacy` (3DES/RC2).

## Summary

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -aes256 -out private.key
openssl req -new -key private.key -out request.csr
openssl x509 -req -in request.csr -signkey private.key -out certificate.crt -days 365
openssl x509 -in certificate.crt -text -noout
```

## References

* <https://www.keycdn.com/blog/openssl-tutorial>
* <https://www.openssl.org/>
* <https://docs.openssl.org/master/man1/>
