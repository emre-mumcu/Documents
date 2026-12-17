# Rainbow Text

Animated gradient text using `background-clip: text`.

```css
.rainbow {
    padding: 10px;
    font-size: 2.3rem;
    color: red; /* Fallback for browsers without background-clip: text */

    background: linear-gradient(to right, violet, indigo, blue, green, yellow, orange, red);
    background-size: 400% 100%; /* animation */
    -webkit-background-clip: text;
    background-clip: text;
    -webkit-text-fill-color: transparent;
    color: transparent;

    animation: rainbow_animation 25s ease-in-out infinite; /* animation */
}

@keyframes rainbow_animation {
    0%, 100% {
        background-position: 0 0;
    }

    50% {
        background-position: 100% 0;
    }
}

/* Respect users who prefer less motion */
@media (prefers-reduced-motion: reduce) {
    .rainbow {
        animation: none;
    }
}
```

```html
<h1 class="rainbow">Rainbow Text</h1>
```

> The `-moz-`/`-o-`/`-webkit-linear-gradient` prefixes are no longer needed. `-webkit-background-clip: text` is still required by some Chromium/Safari versions.
