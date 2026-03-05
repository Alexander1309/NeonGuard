// =================== CONFIGURACIÓN Y DATOS ===================
const CONFIG = {
  marca: "NeonGuard",
  logoUrl: "https://cdn.example.com/neonguard/logo.png",
  precioVenta: 3459,
  costoProduccion: 2239,
  puntoEquilibrio: 31,
  inversion: 91912,
  premium: {
    mensual: 149,
    anual: 1490,
  },
  moneda: "MXN",
};

const PRODUCTOS = [
  {
    id: "KIT-NG-001",
    sku: "NG-KIT-BASE",
    nombre: "Kit NeonGuard",
    categoria: "kit",
    precio: 3459,
    img: "assets/img/kit.jpg",
    stock: 50,
    destacado: true,
    incluye: [
      "Sábana con sensores",
      "Pulsera biométrica",
      "Módulo de conexión/carga",
      "App (plan base)",
    ],
    especificaciones: {
      dimensiones: "Cuna estándar",
      materiales: "Tela hipoalergénica, sensores presión",
      rango: "SpO₂ 70–100%, Pulso 40–240 bpm",
      conectividad: "BLE/Wi‑Fi",
      autonomia: "Hasta 12h (respaldo)",
      compatibilidad: "iOS 12+ / Android 8+",
    },
  },
  {
    id: "NG-SAB-STD",
    sku: "NG-SAB-STD",
    nombre: "Sábana con sensores",
    categoria: "sabana",
    precio: 1299,
    img: "assets/img/sabana.jpg",
    stock: 120,
    variantes: ["RN", "M", "L"],
  },
  {
    id: "NG-PUL-001",
    sku: "NG-PUL-001",
    nombre: "Pulsera biométrica",
    categoria: "pulsera",
    precio: 850,
    img: "assets/img/pulsera.jpg",
    stock: 90,
  },
  {
    id: "NG-CAR-BASE",
    sku: "NG-CAR-BASE",
    nombre: "Cargador / Base",
    categoria: "cargador",
    precio: 500,
    img: "assets/img/cargador.jpg",
    stock: 180,
  },
  {
    id: "NG-BAN-CLAS",
    sku: "NG-BAN-CLAS",
    nombre: "Bandas/Correas",
    categoria: "bandas",
    precio: 199,
    img: "assets/img/correas.jpg",
    stock: 140,
  },
  {
    id: "NG-BAT-12H",
    sku: "NG-BAT-12H",
    nombre: "Batería de respaldo",
    categoria: "bateria",
    precio: 659,
    img: "assets/img/bateria.jpg",
    stock: 75,
  },
];

const TESTIMONIOS = [
  {
    nombre: "Laura G.",
    texto: "Dormimos más tranquilos. La app avisa en segundos.",
  },
  {
    nombre: "Clínica Nacer",
    texto: "Fácil de implementar en neonatología. Soporte excelente.",
  },
  {
    nombre: "Carlos P.",
    texto: "Instalación simple y reportes útiles para pediatra.",
  },
];

const FAQ_DATA = [
  [
    "¿Cómo se lava la sábana con sensores?",
    "Retira el módulo electrónico y lava a mano o en ciclo delicado. Secado a la sombra.",
  ],
  [
    "¿La pulsera es hipoalergénica?",
    "Sí, materiales grado piel, libres de látex y níquel.",
  ],
  [
    "¿La app funciona sin internet?",
    "Sí localmente por BLE/Wi‑Fi; para historial en nube requiere conexión.",
  ],
  [
    "¿Qué mide exactamente?",
    "Pulso (bpm) y saturación de oxígeno (SpO₂). La sábana detecta movimientos anormales.",
  ],
  [
    "¿Qué pasa si se corta la luz?",
    "El sistema tiene batería de respaldo hasta 12 horas.",
  ],
  ["¿Qué teléfonos son compatibles?", "iOS 12+ y Android 8+ en adelante."],
  ["¿Qué tallas de sábana existen?", "RN, M y L. Ver tabla en la tienda."],
  [
    "¿Cómo funciona el plan Premium?",
    "Guarda historial completo, genera reportes y soporte prioritario.",
  ],
  ["¿Cuál es la garantía?", "12 meses contra defectos de fabricación."],
  [
    "¿Cómo contacto soporte?",
    "WhatsApp Business y correo soporte@neonguard.mx.",
  ],
];

// =================== UTILIDADES ===================
const Utils = {
  // Selector de elementos
  $(selector, context = document) {
    return context.querySelector(selector);
  },

  // Selector múltiple
  $$(selector, context = document) {
    return Array.from(context.querySelectorAll(selector));
  },

  // Formatear precio
  formatPrice(price) {
    return new Intl.NumberFormat("es-MX", {
      style: "currency",
      currency: CONFIG.moneda,
    })
      .format(price)
      .replace(".00", "");
  },

  // Crear elemento HTML
  createElement(tag, className = "", innerHTML = "") {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (innerHTML) element.innerHTML = innerHTML;
    return element;
  },

  // Debounce function
  debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(timeout);
        func(...args);
      };
      clearTimeout(timeout);
      timeout = setTimeout(later, wait);
    };
  },

  // Obtener producto por ID
  getProductById(id) {
    return PRODUCTOS.find((product) => product.id === id);
  },
};

// =================== GESTIÓN DE CARRITO ===================
const CartManager = {
  storageKey: "neonguard_cart_v2",

  // Leer carrito del localStorage
  getCart() {
    try {
      return JSON.parse(localStorage.getItem(this.storageKey)) || [];
    } catch (error) {
      console.error("Error al leer carrito:", error);
      return [];
    }
  },

  // Guardar carrito en localStorage
  saveCart(cart) {
    try {
      localStorage.setItem(this.storageKey, JSON.stringify(cart));
      this.updateCartDisplay();
    } catch (error) {
      console.error("Error al guardar carrito:", error);
    }
  },

  // Agregar producto al carrito
  addToCart(productId, quantity = 1) {
    const cart = this.getCart();
    const existingItem = cart.find((item) => item.id === productId);

    if (existingItem) {
      existingItem.quantity += quantity;
    } else {
      cart.push({ id: productId, quantity });
    }

    this.saveCart(cart);
    this.showNotification("Producto agregado al carrito");
  },

  // Remover producto del carrito
  removeFromCart(productId) {
    const cart = this.getCart().filter((item) => item.id !== productId);
    this.saveCart(cart);
    this.showNotification("Producto removido del carrito");
  },

  // Actualizar cantidad
  updateQuantity(productId, quantity) {
    const cart = this.getCart().map((item) =>
      item.id === productId
        ? { ...item, quantity: Math.max(1, quantity) }
        : item
    );
    this.saveCart(cart);
  },

  // Limpiar carrito
  clearCart() {
    this.saveCart([]);
  },

  // Obtener total del carrito
  getCartTotal() {
    return this.getCart().reduce((total, item) => {
      const product = Utils.getProductById(item.id);
      return total + (product ? product.precio * item.quantity : 0);
    }, 0);
  },

  // Obtener cantidad total de items
  getTotalItems() {
    return this.getCart().reduce((total, item) => total + item.quantity, 0);
  },

  // Actualizar display del carrito
  updateCartDisplay() {
    const cartCount = Utils.$("#cart-count");
    const cartTotal = Utils.$("#cart-total");
    const cartItems = Utils.$("#cart-items");

    if (cartCount) {
      cartCount.textContent = this.getTotalItems();
    }

    if (cartTotal) {
      cartTotal.textContent = Utils.formatPrice(this.getCartTotal());
    }

    if (cartItems) {
      this.renderCartItems();
    }
  },

  // Renderizar items del carrito
  renderCartItems() {
    const container = Utils.$("#cart-items");
    const cart = this.getCart();

    if (!container) return;

    if (cart.length === 0) {
      container.innerHTML = '<p class="text-center">Tu carrito está vacío</p>';
      return;
    }

    container.innerHTML = cart
      .map((item) => {
        const product = Utils.getProductById(item.id);
        if (!product) return "";

        return `
        <div class="cart-item">
          <img src="${product.img}" alt="${
          product.nombre
        }" class="cart-item-image">
          <div class="cart-item-info">
            <h4>${product.nombre}</h4>
            <p class="product-sku">SKU: ${product.sku}</p>
            <p class="product-price">${Utils.formatPrice(product.precio)} × ${
          item.quantity
        }</p>
          </div>
          <div class="quantity-controls">
            <button class="quantity-btn" data-action="decrease" data-id="${
              item.id
            }">-</button>
            <span class="quantity-display">${item.quantity}</span>
            <button class="quantity-btn" data-action="increase" data-id="${
              item.id
            }">+</button>
            <button class="btn-ghost" data-action="remove" data-id="${
              item.id
            }" title="Eliminar">✕</button>
          </div>
        </div>
      `;
      })
      .join("");

    // Agregar event listeners
    this.bindCartEvents();
  },

  // Vincular eventos del carrito
  bindCartEvents() {
    const container = Utils.$("#cart-items");
    if (!container) return;

    container.addEventListener("click", (e) => {
      const action = e.target.dataset.action;
      const productId = e.target.dataset.id;

      if (!action || !productId) return;

      const cart = this.getCart();
      const item = cart.find((i) => i.id === productId);

      if (!item) return;

      switch (action) {
        case "increase":
          this.updateQuantity(productId, item.quantity + 1);
          break;
        case "decrease":
          this.updateQuantity(productId, item.quantity - 1);
          break;
        case "remove":
          this.removeFromCart(productId);
          break;
      }
    });
  },

  // Mostrar notificación
  showNotification(message) {
    // Crear y mostrar notificación temporal
    const notification = Utils.createElement("div", "notification", message);
    document.body.appendChild(notification);

    setTimeout(() => {
      notification.remove();
    }, 3000);
  },
};

// =================== GESTIÓN DE NAVEGACIÓN ===================
const Router = {
  routes: {
    "": "inicio",
    inicio: "inicio",
    "como-funciona": "comoFunciona",
    tienda: "tienda",
    premium: "premium",
    comparativa: "comparativa",
    faq: "faq",
    contacto: "contacto",
  },

  init() {
    // Escuchar cambios en el hash
    window.addEventListener("hashchange", () => this.handleRoute());
    window.addEventListener("load", () => this.handleRoute());

    // Vincular enlaces de navegación
    Utils.$$("[data-link]").forEach((link) => {
      link.addEventListener("click", (e) => {
        e.preventDefault();
        const href = link.getAttribute("href");
        window.location.hash = href;
      });
    });
  },

  handleRoute() {
    const hash = window.location.hash.slice(2) || ""; // Remover '#/'
    const route = this.routes[hash] || "notFound";

    this.setActiveNavLink(hash);
    ViewManager.renderView(route);
  },

  setActiveNavLink(route) {
    Utils.$$(".nav-link").forEach((link) => {
      link.classList.remove("active");
      if (link.getAttribute("href") === `#/${route}`) {
        link.classList.add("active");
      }
    });
  },
};

// =================== GESTIÓN DE VISTAS ===================
const ViewManager = {
  renderView(viewName) {
    const app = Utils.$("#app");
    if (!app) return;

    const content = this.getViewContent(viewName);
    app.innerHTML = content;

    // Ejecutar scripts específicos de la vista
    this.executeViewScript(viewName);

    // Vincular eventos comunes
    this.bindCommonEvents();
  },

  getViewContent(viewName) {
    const views = {
      inicio: this.getInicioView(),
      comoFunciona: this.getComoFuncionaView(),
      tienda: this.getTiendaView(),
      premium: this.getPremiumView(),
      comparativa: this.getComparativaView(),
      faq: this.getFaqView(),
      contacto: this.getContactoView(),
      notFound: this.getNotFoundView(),
    };

    return views[viewName] || views.notFound;
  },

  getInicioView() {
    return `
      <section class="hero">
        <div class="container">
          <div class="hero-content">
            <div class="hero-text">
              <div class="badge mb-2">🏠 Hogar y clínicas</div>
              <h1>NeonGuard: monitoreo inteligente del sueño para bebés</h1>
              <p>Sábana con sensores + pulsera biométrica + app con IA. Doble protección: movimientos y signos vitales. Alertas inmediatas para actuar a tiempo.</p>
              <div class="price">${Utils.formatPrice(CONFIG.precioVenta)}</div>
              <div class="hero-actions">
                <button class="btn btn-primary" data-add-to-cart="KIT-NG-001">
                  🛒 Comprar ahora
                </button>
								<a href="#/tienda" class="btn btn-secondary" data-link>
									Repuestos
								</a>
              </div>
              <p class="mt-2" style="font-size: 0.9rem; opacity: 0.8;">
                Informa y alerta; no sustituye diagnóstico, tratamiento ni supervisión médica profesional.
              </p>
            </div>
            <div class="hero-image">
              <img src="assets/img/kit2.jpg" alt="Kit NeonGuard: sábana sensorizada, pulsera y app móvil" width="600" height="400">
            </div>
          </div>
        </div>
      </section>

      <section class="section section-alt">
        <div class="container">
          <h2 class="text-center mb-4">El problema que resolvemos</h2>
          <div class="text-center">
            <p style="max-width: 800px; margin: 0 auto; font-size: 1.125rem;">
              Cada año, miles de bebés pierden la vida durante el sueño por alteraciones en el pulso, 
              movimientos bruscos o falta de oxigenación; muchas señales pasan desapercibidas. 
              NeonGuard actúa como un guardián silencioso que detecta, analiza y alerta para que puedas intervenir a tiempo.
            </p>
          </div>
        </div>
      </section>

      <section class="section">
        <div class="container">
          <h2 class="text-center mb-4">Cómo funciona</h2>
          <div class="steps-grid">
            ${this.getStepsHTML()}
          </div>
        </div>
      </section>

      <section class="section section-alt">
        <div class="container">
          <h2 class="text-center mb-4">Beneficios y características</h2>
          <div class="features-grid">
            ${this.getFeaturesHTML()}
          </div>
        </div>
      </section>
    `;
  },

  getComoFuncionaView() {
    return `
      <section class="section">
        <div class="container">
          <h1 class="text-center mb-4">Cómo funciona NeonGuard</h1>
          <div class="steps-grid">
            ${this.getStepsHTML()}
          </div>
        </div>
      </section>

      <section class="section section-alt">
        <div class="container">
          <h2 class="text-center mb-4">Tecnología avanzada</h2>
          <div class="grid grid-2">
            <div class="card">
              <h3>🧠 Inteligencia Artificial</h3>
              <p>Nuestro motor de IA analiza patrones de sueño, aprende del comportamiento del bebé y puede anticipar situaciones de riesgo antes de que se conviertan en emergencias.</p>
            </div>
            <div class="card">
              <h3>📱 App móvil intuitiva</h3>
              <p>Interfaz simple y clara que muestra datos en tiempo real, historial de patrones de sueño y permite configurar alertas personalizadas según las necesidades de cada bebé.</p>
            </div>
          </div>
        </div>
      </section>
    `;
  },

  getTiendaView() {
    return `
      <section class="section">
        <div class="container">
          <h1 class="mb-4">Tienda NeonGuard</h1>
          <div class="shop-layout">
            <aside class="filters">
              <h3 class="mb-3">Filtros</h3>
              <div class="filter-group">
                <label for="search-input">Buscar producto</label>
                <input type="text" id="search-input" placeholder="Nombre del producto...">
              </div>
              <div class="filter-group">
                <label for="category-select">Categoría</label>
                <select id="category-select">
                  <option value="">Todas las categorías</option>
                </select>
              </div>
              <div class="filter-group">
                <label for="price-range">Precio máximo: <span id="price-display">${Utils.formatPrice(
                  3500
                )}</span></label>
                <input type="range" id="price-range" min="100" max="3500" value="3500">
              </div>
              <button class="btn btn-ghost" id="clear-filters">Limpiar filtros</button>
              
              <div class="card mt-4">
                <h4 class="mb-2">Kit Completo</h4>
                <div class="price mb-2">${Utils.formatPrice(
                  CONFIG.precioVenta
                )}</div>
                <button class="btn btn-primary" data-add-to-cart="KIT-NG-001">
                  Agregar Kit
                </button>
                <p class="mt-2" style="font-size: 0.9rem;">
                  Incluye todo lo necesario para empezar.
                </p>
              </div>
            </aside>

            <div>
              <h2 class="mb-3">Repuestos y Accesorios</h2>
              <div class="products-grid" id="products-container">
                <!-- Los productos se cargarán aquí -->
              </div>
            </div>
          </div>
        </div>
      </section>

      <section class="section section-alt">
        <div class="container">
          <h2 class="mb-4">Especificaciones técnicas</h2>
          ${this.getSpecificationsTable()}
        </div>
      </section>
    `;
  },

  getPremiumView() {
    return `
      <section class="section">
        <div class="container">
          <h1 class="text-center mb-4">Suscripción Premium</h1>
          <div class="grid grid-3 mb-4">
            <div class="card card-blue">
              <h3>📊 Historial completo</h3>
              <p>Acceso ilimitado al historial de datos y reportes detallados listos para consulta médica.</p>
            </div>
            <div class="card card-blue">
              <h3>📋 Reportes médicos</h3>
              <p>Descarga de reportes profesionales para tu pediatra y registros clínicos oficiales.</p>
            </div>
            <div class="card card-blue">
              <h3>🚀 Soporte prioritario</h3>
              <p>Canal especializado para resolver dudas críticas con tiempo de respuesta garantizado.</p>
            </div>
          </div>

          <div class="grid grid-2 text-center">
            <div class="card">
              <h3>Plan Mensual</h3>
              <div class="price mb-3">${Utils.formatPrice(
                CONFIG.premium.mensual
              )}</div>
              <button class="btn btn-primary" onclick="alert('Demo suscripción mensual')">
                Probar 30 días gratis
              </button>
              <p class="mt-2" style="font-size: 0.9rem;">Sin compromiso, cancela cuando quieras</p>
            </div>
            <div class="card">
              <h3>Plan Anual</h3>
              <div class="price mb-1">${Utils.formatPrice(
                CONFIG.premium.anual
              )}</div>
              <div class="badge mb-3">💰 2 meses gratis</div>
              <button class="btn btn-primary" onclick="alert('Demo suscripción anual')">
                Probar 30 días gratis
              </button>
              <p class="mt-2" style="font-size: 0.9rem;">Mejor valor, ahorra ${Utils.formatPrice(
                CONFIG.premium.mensual * 2
              )}</p>
            </div>
          </div>
        </div>
      </section>
    `;
  },

  getComparativaView() {
    return `
      <section class="section">
        <div class="container">
          <h1 class="text-center mb-4">Comparativa con la competencia</h1>
          <div class="table-responsive">
            <table class="table">
              <thead>
                <tr>
                  <th>Característica</th>
                  <th class="text-blue">NeonGuard</th>
                  <th>Owlet Smart Sock</th>
                  <th>Nanit Baby Monitor</th>
                </tr>
              </thead>
              <tbody>
                <tr><td>Detección de movimientos físicos</td><td>✅ Sábana sensorizada</td><td>❌</td><td>❌</td></tr>
                <tr><td>Monitoreo biométrico (pulso/SpO₂)</td><td>✅ Pulsera especializada</td><td>✅</td><td>❌</td></tr>
                <tr><td>Alertas en tiempo real</td><td>✅ Inmediatas</td><td>⚠️ Depende de configuración</td><td>✅ Depende WiFi</td></tr>
                <tr><td>Batería de respaldo</td><td>✅ 12 horas</td><td>❌</td><td>❌</td></tr>
                <tr><td>Inteligencia artificial predictiva</td><td>✅ Motor avanzado</td><td>❌</td><td>❌</td></tr>
                <tr><td>Facilidad de instalación</td><td>✅ 5 minutos</td><td>⚠️ Requiere configuración</td><td>✅</td></tr>
                <tr><td>Precio</td><td class="text-blue">${Utils.formatPrice(
                  CONFIG.precioVenta
                )}</td><td>$5,556.43</td><td>$8,874.34</td></tr>
              </tbody>
            </table>
          </div>
        </div>
      </section>
    `;
  },

  getFaqView() {
    return `
      <section class="section">
        <div class="container">
          <h1 class="text-center mb-4">Preguntas frecuentes</h1>
          <div class="faq-container">
            ${FAQ_DATA.map(
              ([question, answer], index) => `
              <div class="faq-item" data-faq="${index}">
                <div class="faq-question">
                  <span>${question}</span>
                  <span class="faq-toggle">+</span>
                </div>
                <div class="faq-answer">
                  <p>${answer}</p>
                </div>
              </div>
            `
            ).join("")}
          </div>
        </div>
      </section>
    `;
  },

  getContactoView() {
    const whatsappText = encodeURIComponent(
      "Hola NeonGuard, quiero hablar con un asesor sobre el kit de monitoreo."
    );

    return `
      <section class="section">
        <div class="container">
          <h1 class="text-center mb-4">Contacto y soporte</h1>
          <div class="grid grid-3">
            <div class="card text-center">
              <h3>💬 WhatsApp</h3>
              <p class="mb-3">Habla directamente con nuestros asesores especializados</p>
              <a href="https://wa.me/5218660000000?text=${whatsappText}" 
                 target="_blank" 
                 rel="noopener" 
                 class="btn btn-primary">
                Abrir WhatsApp
              </a>
            </div>
            
            <div class="card">
              <h3>📧 Newsletter</h3>
              <p class="mb-3">Recibe novedades y consejos de cuidado infantil</p>
              <form id="newsletter-form">
                <div class="filter-group">
                  <input type="email" id="newsletter-email" placeholder="tu@correo.mx" required>
                </div>
                <button type="submit" class="btn btn-primary">Suscribirme</button>
              </form>
            </div>
            
            <div class="card text-center">
              <h3>🛠️ Soporte técnico</h3>
              <p class="mb-3">Para problemas técnicos y garantías</p>
              <p><strong>Email:</strong> soporte@neonguard.mx</p>
              <p><strong>Horario:</strong> Lun-Vie 9AM-6PM</p>
            </div>
          </div>
        </div>
      </section>

      <section class="section section-alt">
        <div class="container">
          <h2 class="text-center mb-4">Información para inversores</h2>
          <div class="grid grid-4 text-center">
            <div class="card">
              <h4>Costo de producción</h4>
              <div class="price text-blue">${Utils.formatPrice(
                CONFIG.costoProduccion
              )}</div>
            </div>
            <div class="card">
              <h4>Precio de venta</h4>
              <div class="price text-blue">${Utils.formatPrice(
                CONFIG.precioVenta
              )}</div>
            </div>
            <div class="card">
              <h4>Punto de equilibrio</h4>
              <div class="price text-blue">${
                CONFIG.puntoEquilibrio
              } unidades</div>
            </div>
            <div class="card">
              <h4>Inversión requerida</h4>
              <div class="price text-blue">${Utils.formatPrice(
                CONFIG.inversion
              )}</div>
            </div>
          </div>
          <div class="text-center mt-4">
            <p class="mb-3">Estado actual: prototipo funcional listo para escalar producción</p>
            <button class="btn btn-primary" onclick="alert('Solicitud de deck para inversores - Demo')">
              Solicitar presentación para inversores
            </button>
          </div>
        </div>
      </section>
    `;
  },

  getNotFoundView() {
    return `
      <section class="section">
        <div class="container text-center">
          <h1>Página no encontrada</h1>
          <p>Lo sentimos, la página que buscas no existe.</p>
          <a href="#/inicio" class="btn btn-primary" data-link>Volver al inicio</a>
        </div>
      </section>
    `;
  },

  // Funciones auxiliares para generar HTML
  getStepsHTML() {
    const steps = [
      {
        number: 1,
        title: "Sábana con sensores",
        description:
          "Detecta movimientos anormales o bruscos por cambios de presión en tiempo real.",
      },
      {
        number: 2,
        title: "Pulsera biométrica",
        description:
          "Mide continuamente pulso cardíaco y saturación de oxígeno (SpO₂).",
      },
      {
        number: 3,
        title: "App móvil",
        description:
          "Dashboard en tiempo real con alertas inmediatas para iOS y Android.",
      },
      {
        number: 4,
        title: "Motor de IA",
        description:
          "Analiza patrones de sueño, aprende del uso y anticipa situaciones de riesgo.",
      },
    ];

    return steps
      .map(
        (step) => `
      <div class="step">
        <div class="step-number">${step.number}</div>
        <h3>${step.title}</h3>
        <p>${step.description}</p>
      </div>
    `
      )
      .join("");
  },

  getFeaturesHTML() {
    const features = [
      {
        icon: "🔔",
        title: "Alertas en tiempo real",
        description:
          "Notificaciones inmediatas ante cualquier anomalía detectada",
      },
      {
        icon: "🔋",
        title: "Batería de respaldo",
        description: "Hasta 12 horas de funcionamiento sin electricidad",
      },
      {
        icon: "🧠",
        title: "Doble detección",
        description:
          "Combina sensores físicos y biométricos para mayor precisión",
      },
      {
        icon: "☁️",
        title: "Datos en la nube",
        description: "Historial completo y reportes médicos con plan Premium",
      },
      {
        icon: "🧼",
        title: "Materiales seguros",
        description: "Componentes hipoalergénicos, cómodos y fáciles de lavar",
      },
      {
        icon: "🔒",
        title: "Seguridad digital",
        description: "Cifrado de datos y soporte técnico especializado",
      },
    ];

    return features
      .map(
        (feature) => `
      <div class="feature">
        <div class="feature-icon">${feature.icon}</div>
        <div class="feature-content">
          <h3>${feature.title}</h3>
          <p>${feature.description}</p>
        </div>
      </div>
    `
      )
      .join("");
  },

  getSpecificationsTable() {
    const kit = PRODUCTOS.find((p) => p.id === "KIT-NG-001");
    if (!kit || !kit.especificaciones) return "";

    return `
      <table class="table">
        <tbody>
          ${Object.entries(kit.especificaciones)
            .map(
              ([key, value]) => `
            <tr>
              <th style="text-transform: capitalize;">${key.replace(
                /([A-Z])/g,
                " $1"
              )}</th>
              <td>${value}</td>
            </tr>
          `
            )
            .join("")}
        </tbody>
      </table>
    `;
  },

  // Ejecutar scripts específicos de vista
  executeViewScript(viewName) {
    switch (viewName) {
      case "tienda":
        this.initShopFilters();
        break;
      case "faq":
        this.initFAQ();
        break;
      case "contacto":
        this.initNewsletterForm();
        break;
    }
  },

  // Vincular eventos comunes
  bindCommonEvents() {
    // Botones de agregar al carrito
    Utils.$$("[data-add-to-cart]").forEach((button) => {
      button.addEventListener("click", () => {
        const productId = button.dataset.addToCart;
        CartManager.addToCart(productId);
        CartDrawer.open();
      });
    });

    // Enlaces de navegación
    Utils.$$("[data-link]").forEach((link) => {
      link.addEventListener("click", (e) => {
        e.preventDefault();
        const href = link.getAttribute("href");
        window.location.hash = href;
      });
    });
  },

  // Inicializar filtros de tienda
  initShopFilters() {
    const searchInput = Utils.$("#search-input");
    const categorySelect = Utils.$("#category-select");
    const priceRange = Utils.$("#price-range");
    const priceDisplay = Utils.$("#price-display");
    const clearFilters = Utils.$("#clear-filters");
    const productsContainer = Utils.$("#products-container");

    if (!productsContainer) return;

    // Poblar categorías
    const categories = [
      ...new Set(
        PRODUCTOS.filter((p) => p.categoria !== "kit").map((p) => p.categoria)
      ),
    ];
    categorySelect.innerHTML =
      '<option value="">Todas las categorías</option>' +
      categories
        .map(
          (cat) =>
            `<option value="${cat}">${
              cat.charAt(0).toUpperCase() + cat.slice(1)
            }</option>`
        )
        .join("");

    // Función para filtrar productos
    const filterProducts = Utils.debounce(() => {
      const searchTerm = searchInput.value.toLowerCase();
      const selectedCategory = categorySelect.value;
      const maxPrice = parseInt(priceRange.value);

      priceDisplay.textContent = Utils.formatPrice(maxPrice);

      const filteredProducts = PRODUCTOS.filter((product) => {
        if (product.categoria === "kit") return false;

        const matchesSearch =
          product.nombre.toLowerCase().includes(searchTerm) ||
          product.sku.toLowerCase().includes(searchTerm);
        const matchesCategory =
          !selectedCategory || product.categoria === selectedCategory;
        const matchesPrice = product.precio <= maxPrice;

        return matchesSearch && matchesCategory && matchesPrice;
      });

      this.renderProducts(filteredProducts, productsContainer);
    }, 300);

    // Event listeners
    searchInput.addEventListener("input", filterProducts);
    categorySelect.addEventListener("change", filterProducts);
    priceRange.addEventListener("input", filterProducts);

    clearFilters.addEventListener("click", () => {
      searchInput.value = "";
      categorySelect.value = "";
      priceRange.value = "3500";
      filterProducts();
    });

    // Renderizar productos iniciales
    filterProducts();
  },

  // Renderizar productos
  renderProducts(products, container) {
    if (products.length === 0) {
      container.innerHTML =
        '<p class="text-center">No se encontraron productos que coincidan con los filtros.</p>';
      return;
    }

    container.innerHTML = products
      .map(
        (product) => `
      <div class="product-card">
        <img src="${product.img}" alt="${product.nombre}" class="product-image">
        <div class="product-content">
          <h3 class="product-title">${product.nombre}</h3>
          <p class="product-sku">SKU: ${product.sku}</p>
          <div class="product-price">${Utils.formatPrice(product.precio)}</div>
          <button class="btn btn-primary" data-add-to-cart="${product.id}">
            Agregar al carrito
          </button>
          ${
            product.stock < 10
              ? `<p class="mt-1" style="color: var(--warning); font-size: 0.875rem;">Solo quedan ${product.stock} unidades</p>`
              : ""
          }
        </div>
      </div>
    `
      )
      .join("");

    // Re-vincular eventos
    this.bindCommonEvents();
  },

  // Inicializar FAQ
  initFAQ() {
    Utils.$$(".faq-item").forEach((item) => {
      const question = item.querySelector(".faq-question");
      const toggle = item.querySelector(".faq-toggle");

      question.addEventListener("click", () => {
        const isOpen = item.classList.contains("open");

        // Cerrar todos los otros FAQs
        Utils.$$(".faq-item").forEach((otherItem) => {
          if (otherItem !== item) {
            otherItem.classList.remove("open");
            otherItem.querySelector(".faq-toggle").textContent = "+";
          }
        });

        // Toggle del actual
        item.classList.toggle("open");
        toggle.textContent = isOpen ? "+" : "−";
      });
    });
  },

  // Inicializar formulario de newsletter
  initNewsletterForm() {
    const form = Utils.$("#newsletter-form");
    if (!form) return;

    form.addEventListener("submit", (e) => {
      e.preventDefault();

      const emailInput = Utils.$("#newsletter-email");
      const email = emailInput.value.trim();

      if (!email) {
        alert("Por favor, ingresa un correo electrónico válido.");
        return;
      }

      // Simular suscripción
      alert(`¡Gracias! Te hemos suscrito con el correo: ${email}`);
      emailInput.value = "";
    });
  },
};

// =================== GESTIÓN DEL CARRITO DRAWER ===================
const CartDrawer = {
  init() {
    const openCartBtn = Utils.$("#open-cart");
    const closeCartBtn = Utils.$("#close-cart");
    const checkoutBtns = Utils.$$("[data-checkout]");

    if (openCartBtn) {
      openCartBtn.addEventListener("click", () => this.open());
    }

    if (closeCartBtn) {
      closeCartBtn.addEventListener("click", () => this.close());
    }

    checkoutBtns.forEach((btn) => {
      btn.addEventListener("click", () => {
        const method = btn.dataset.checkout;
        this.checkout(method);
      });
    });

    // Cerrar con escape
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        this.close();
      }
    });

    // Actualizar display inicial
    CartManager.updateCartDisplay();
  },

  open() {
    const drawer = Utils.$("#cart-drawer");
    if (drawer) {
      drawer.classList.add("open");
      CartManager.renderCartItems();
    }
  },

  close() {
    const drawer = Utils.$("#cart-drawer");
    if (drawer) {
      drawer.classList.remove("open");
    }
  },

  checkout(method) {
    const cart = CartManager.getCart();
    if (cart.length === 0) {
      alert("Tu carrito está vacío");
      return;
    }

    const total = CartManager.getCartTotal();
    alert(`Demo de pago con ${method}. Total: ${Utils.formatPrice(total)}`);
  },
};

// =================== NAVEGACIÓN MÓVIL ===================
const MobileNav = {
  init() {
    const mobileNavToggle = Utils.$(".mobile-nav-toggle");
    const navMenu = Utils.$(".nav-menu");
    const overlay = Utils.$("#mobile-nav-overlay");

    if (!mobileNavToggle || !navMenu) return;

    // Toggle del menú móvil
    mobileNavToggle.addEventListener("click", () => {
      this.toggleMenu();
    });

    // Cerrar menú al hacer clic en el overlay
    if (overlay) {
      overlay.addEventListener("click", () => {
        this.closeMenu();
      });
    }

    // Cerrar menú al hacer clic en un enlace
    navMenu.addEventListener("click", (e) => {
      if (e.target.classList.contains("nav-link")) {
        this.closeMenu();
      }
    });

    // Cerrar menú con tecla Escape
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        this.closeMenu();
      }
    });
  },

  toggleMenu() {
    const navMenu = Utils.$(".nav-menu");
    if (navMenu.classList.contains("active")) {
      this.closeMenu();
    } else {
      this.openMenu();
    }
  },

  openMenu() {
    const mobileNavToggle = Utils.$(".mobile-nav-toggle");
    const navMenu = Utils.$(".nav-menu");
    const overlay = Utils.$("#mobile-nav-overlay");
    const body = document.body;

    navMenu.classList.add("active");
    mobileNavToggle.classList.add("active");
    if (overlay) overlay.classList.add("active");
    body.style.overflow = "hidden"; // Prevenir scroll del body
  },

  closeMenu() {
    const mobileNavToggle = Utils.$(".mobile-nav-toggle");
    const navMenu = Utils.$(".nav-menu");
    const overlay = Utils.$("#mobile-nav-overlay");
    const body = document.body;

    navMenu.classList.remove("active");
    mobileNavToggle.classList.remove("active");
    if (overlay) overlay.classList.remove("active");
    body.style.overflow = ""; // Restaurar scroll del body
  },
};

// =================== INICIALIZACIÓN ===================
document.addEventListener("DOMContentLoaded", () => {
  // Inicializar módulos
  Router.init();
  CartManager.updateCartDisplay();
  CartDrawer.init();
  MobileNav.init();

  console.log("NeonGuard App iniciada correctamente");
});
