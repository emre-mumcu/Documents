# Qubes OS

## After Install Configuration

If the initial setup (creation of the default qubes, templates and USB/sys-net settings) was skipped or failed during installation, run it again in dom0:

```bash
sudo /usr/libexec/initial-setup/initial-setup-graphical
```

## Update

```bash
# dom0 and templates (Qubes 4.2+)
sudo qubes-dom0-update
qubes-vm-update --all
```

Or use the **Qubes Update** tool from the menu.

## References

* <https://www.qubes-os.org/doc/>
* <https://www.qubes-os.org/doc/how-to-update/>
