# Shadow DOM

Shadow DOM, bir elementin (host) içine sayfanın geri kalanından **izole** edilmiş ayrı bir DOM ağacı (shadow root) bağlar. Sayfadaki CSS shadow root içindeki elemanları etkilemez; shadow root içindeki CSS de sayfaya sızmaz. Web Components (Custom Elements) ile birlikte kullanılır.

* `attachShadow({ mode: "open" })`: shadow root'a dışarıdan `element.shadowRoot` ile erişilebilir.
* `mode: "closed"`: `element.shadowRoot` `null` döner.
* Bir elemana yalnızca bir kez shadow root eklenebilir.

## 1. Bootstrap'i İzole Etmek

Bootstrap CSS yalnızca widget içinde geçerli olur, sayfanın stillerini etkilemez:

```html
<div id="widget"></div>

<script>
  const host = document.querySelector("#widget");
  const shadow = host.attachShadow({ mode: "open" });

  shadow.innerHTML = `
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">

    <div class="p-3">
      <button class="btn btn-primary">Bootstrap Buton (izole)</button>
    </div>
  `;
</script>
```

## 2. Shadow Root İçinde Stil Tanımlamak

`button` seçicisi yalnızca shadow root içindeki butonları etkiler:

```html
<div id="app"></div>

<script>
  const host = document.querySelector("#app");
  const shadow = host.attachShadow({ mode: "open" });

  shadow.innerHTML = `
    <style>
      button {
        background: red;
        color: white;
        padding: 10px;
      }
    </style>

    <button>Shadow DOM Butonu</button>
  `;
</script>
```

## 3. Custom Element (Web Component)

```html
<my-widget></my-widget>

<script>
  class MyWidget extends HTMLElement {
    constructor() {
      super();
      const shadow = this.attachShadow({ mode: "open" });

      shadow.innerHTML = `
        <link rel="stylesheet" href="bootstrap.css">
        <div class="container">
          <button class="btn btn-success">Widget Butonu</button>
        </div>
      `;
    }
  }

  customElements.define("my-widget", MyWidget);
</script>
```

Custom element adları en az bir tire (`-`) içermelidir.

## 4. Mevcut İçeriği Shadow DOM'a Taşımak

Host elemanın eski içeriği alınıp shadow root içine yazılır:

```js
const host = document.querySelector("#app");

// eski içerik
const oldContent = host.innerHTML;
host.innerHTML = "";

const shadow = host.attachShadow({ mode: "open" });

shadow.innerHTML = `
  <div class="wrapper">
    ${oldContent}
  </div>
`;
```

> `innerHTML` ile kopyalanan içerikteki olay dinleyicileri (event listeners) kaybolur.

## 5. `<slot>` ile Mevcut İçeriği Göstermek

İçeriği taşımadan, host elemanın çocuklarını (light DOM) shadow root içindeki `<slot>` konumunda gösterir. İçerik sayfada kalır, yalnızca shadow root'taki çerçeve stilleri izoledir:

```html
<div id="app">
  <p>Eski içerik burada</p>
</div>

<script>
  const host = document.querySelector("#app");
  const shadow = host.attachShadow({ mode: "open" });

  shadow.innerHTML = `
    <style>
      .box { border: 2px solid red; padding: 10px; }
    </style>

    <div class="box">
      <slot></slot>
    </div>
  `;
</script>
```

## Kaynaklar

* <https://developer.mozilla.org/en-US/docs/Web/API/Web_components/Using_shadow_DOM>
* <https://developer.mozilla.org/en-US/docs/Web/API/Web_components/Using_custom_elements>
