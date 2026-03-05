# NeonGuard - Sitio Web Oficial

## 🏗️ Estructura del Proyecto

```
NeonGuard Pagina Web/
├── index-new.html          # Nuevo archivo HTML limpio y estructurado
├── index.html              # Archivo original (mantener como respaldo)
├── assets/
│   ├── css/
│   │   └── styles.css      # Estilos CSS puros, paleta azul/blanco 50/50
│   ├── js/
│   │   └── app.js          # JavaScript modular sin dependencias
│   └── img/
│       ├── hero-neonguard.webp
│       ├── kit.webp
│       ├── sabana.webp
│       ├── pulsera.webp
│       ├── cargador.webp
│       ├── bandas.webp
│       ├── bateria.webp
│       ├── cables.webp
│       └── favicon.png
└── README.md               # Este archivo
```

## 🎨 Paleta de Colores Mejorada (50% Blanco / 50% Azul)

### Colores Primarios

- **Azul Principal:** `#2563EB`
- **Azul Oscuro:** `#1D4ED8`
- **Azul Claro:** `#3B82F6`
- **Azul Accent:** `#60A5FA`

### Fondos

- **Blanco Principal:** `#FFFFFF`
- **Blanco Suave:** `#F8FAFC`
- **Azul Suave:** `#EFF6FF`

### Texto

- **Texto Oscuro:** `#1E293B`
- **Texto Medio:** `#64748B`
- **Texto Blanco:** `#FFFFFF`

## 🚀 Características Mejoradas

### Estructura Modular

- **HTML:** Semántico, accesible y limpio
- **CSS:** Variables CSS, diseño responsivo, sin frameworks externos
- **JavaScript:** Módulos ES6, sin jQuery ni dependencias externas

### Funcionalidades

- ✅ SPA (Single Page Application) con enrutamiento por hash
- ✅ Carrito de compras con localStorage
- ✅ Filtros de productos en tiempo real
- ✅ FAQ interactivo
- ✅ Formulario de newsletter
- ✅ Diseño responsivo mobile-first
- ✅ Datos estructurados (JSON-LD) para SEO
- ✅ Accesibilidad web (WCAG)

### Paleta Visual Balanceada

- **50% Elementos Blancos:** Fondos principales, cards, contenido
- **50% Elementos Azules:** Headers, botones, acentos, navegación

## 📱 Responsive Design

### Breakpoints

- **Mobile:** < 640px
- **Tablet:** 640px - 1024px
- **Desktop:** > 1024px

### Adaptaciones

- Navegación colapsible en móvil
- Grid responsivo que se adapta automáticamente
- Carrito lateral que se convierte en fullscreen en móvil
- Tipografía escalable con `clamp()`

## 🛠️ Cómo usar

### Opción 1: Usar el archivo nuevo

1. Renombra `index.html` a `index-old.html`
2. Renombra `index-new.html` a `index.html`
3. Abre `index.html` en tu navegador

### Opción 2: Mantener ambos

- Usa `index-new.html` para desarrollo
- Mantén `index.html` como respaldo

## 🎯 Páginas Disponibles

- **Inicio:** `#/inicio` - Hero, problema, características
- **Cómo funciona:** `#/como-funciona` - Proceso paso a paso
- **Tienda:** `#/tienda` - Catálogo con filtros
- **Premium:** `#/premium` - Planes de suscripción
- **Comparativa:** `#/comparativa` - Vs competencia
- **FAQ:** `#/faq` - Preguntas frecuentes
- **Contacto:** `#/contacto` - Formularios y datos

## 🎨 Componentes UI

### Botones

```html
<button class="btn btn-primary">Primario</button>
<button class="btn btn-secondary">Secundario</button>
<button class="btn btn-ghost">Fantasma</button>
```

### Cards

```html
<div class="card">Contenido</div>
<div class="card card-blue">Card con fondo azul</div>
```

### Grid System

```html
<div class="grid grid-2">...</div>
<!-- 2 columnas -->
<div class="grid grid-3">...</div>
<!-- 3 columnas -->
<div class="grid grid-4">...</div>
<!-- 4 columnas -->
```

## 🔧 Personalización

### Cambiar Colores

Edita las variables CSS en `assets/css/styles.css`:

```css
:root {
  --primary-blue: #2563eb; /* Azul principal */
  --background-white: #ffffff; /* Blanco principal */
  --primary-blue-dark: #1d4ed8; /* Azul oscuro */
  /* ... más variables */
}
```

### Agregar Productos

Edita el array `PRODUCTOS` en `assets/js/app.js`:

```javascript
const PRODUCTOS = [
  {
    id: "NUEVO-PRODUCTO",
    sku: "SKU-001",
    nombre: "Nombre del producto",
    categoria: "categoria",
    precio: 999,
    img: "assets/img/producto.webp",
    stock: 50,
  },
  // ... más productos
];
```

## 📈 SEO y Performance

- ✅ Meta tags completos
- ✅ Open Graph y Twitter Cards
- ✅ Datos estructurados JSON-LD
- ✅ Imágenes optimizadas (WebP)
- ✅ Carga lazy de imágenes
- ✅ CSS y JS minificables
- ✅ Semántica HTML5

## 🌐 Navegadores Compatibles

- Chrome 60+
- Firefox 55+
- Safari 12+
- Edge 79+

## 📝 Notas Técnicas

### JavaScript ES6+ Features

- Módulos ES6
- Arrow functions
- Template literals
- Destructuring
- Classes
- Async/await ready

### CSS Features

- Custom Properties (Variables CSS)
- CSS Grid
- Flexbox
- Media queries
- Animaciones y transiciones

### No Dependencies

- Sin jQuery
- Sin Bootstrap
- Sin frameworks CSS
- Vanilla JavaScript puro
- CSS puro sin preprocesadores

## 🤝 Contribuciones

Para mejorar el sitio:

1. Edita `assets/css/styles.css` para estilos
2. Edita `assets/js/app.js` para funcionalidad
3. Mantén la estructura modular
4. Respeta la paleta de colores 50/50
5. Prueba en múltiples dispositivos

---

**NeonGuard** - Tecnología avanzada para el cuidado infantil
Hecho con ❤️ en México
