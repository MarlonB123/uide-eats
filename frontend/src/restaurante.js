// ─────────────────────────────────────────────────────────────
// restaurante.js – compartido por todas las páginas de restaurante
// ─────────────────────────────────────────────────────────────

// Imágenes por producto — primera coincidencia (más específico → genérico)
var FOOD_IMGS = [
  // ── CARGO ────────────────────────────────────────────────────
  ['papa chicharrón',         'https://plus.unsplash.com/premium_photo-1672363353887-d5a9d1a3c8c3?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'],
  ['pizza jamón y pepperoni', 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400&h=300&fit=crop&auto=format'],
  ['pizza a elección',        'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&h=300&fit=crop&auto=format'],
  ['arepa reina',             'https://loisa.com/cdn/shop/articles/FC71AB14-CED5-447B-959D-0C5F8EF3BCCE_1_copy_1024x.jpg?v=1686240640'],
  ['arepa chorizo',           'https://d1w7312wesee68.cloudfront.net/nakjoXsQ4CxHjfiz_xY8eYydGtIFyHgMMN0lwtNg35c/resize:fit:720:720/plain/s3://toasttab/menu_service/restaurants/bd3b835b-795b-498c-8dbe-be1b65a3b2c8/MenuItem/9415df1e-4797-4f24-b441-17a9bdfc005e.png'],
  ['arepa capresse',          'https://img.magnific.com/foto-gratis/tres-arepas-delicioso-relleno_23-2148742378.jpg?semt=ais_hybrid&w=740&q=80'],
  ['arepa jamón',             'https://images.unsplash.com/photo-1528736235302-52922df5c122?w=400&h=300&fit=crop&auto=format'],
  ['chilli-dog',              'https://images.unsplash.com/photo-1612392166886-ee8475b03af2?w=400&h=300&fit=crop&auto=format'],
  ['combo pizza',             'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=400&h=300&fit=crop&auto=format'],
  ['hamburguesa de pollo',    'https://plus.unsplash.com/premium_photo-1683734511898-8e445318eb2a?q=80&w=1108&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'],

  // ── EL CAPI ──────────────────────────────────────────────────
  ['tostada',                         'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fHRvc3RhZGF8ZW58MHx8MHx8fDA%3D'],
  ['mixto rio grande',                'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400&h=300&fit=crop&auto=format'],
  ['sanduche de pernil',              'https://media.istockphoto.com/id/156603469/es/foto/cerdo-desmenuzado-o-hog-asada-ducha.webp?a=1&b=1&s=612x612&w=0&k=20&c=UvPeE0cFFKGQbUJ6rJ2Cbs_skrJvx_yFIS3veu08jUQ='],
  ['sanduche de pollo en pan árabe',  'https://images.unsplash.com/photo-1716834092510-3be5db563920?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8c2FuZHdpY2glMjBjaGlja2VufGVufDB8fDB8fHww'],
  ['hamburguesa con queso',           'https://images.unsplash.com/photo-1550547660-d9450f859349?w=400&h=300&fit=crop&auto=format'],
  ['turbo bolón',                     'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTcuohjb11Kb4a_4GkaB02gYM7Y8DK7Rjyq7g&s'],
  ['bolón mixto',                     'https://www.ecuraices.com/wp-content/uploads/2026/05/bolon-mixto-de-verde-gastronomia-ecuatoriana.webp'],
  ['mote con chicharrón',             'https://media.elcomercio.com/wp-content/uploads/2025/09/1-16.jpg'],
  ['cevichocho con atún',             'https://vancamps.com.ec/wp-content/uploads/2024/02/cover-web-3.png'],
  ['humita + café',                   'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3X_kPdG64xIwZB-MAYdTclsctndtLt9UX1w&s'],
  ['yogurt con cereal',               'https://images.unsplash.com/photo-1550594645-25c5bd703258?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8eW9ndXJ0JTIwY29uJTIwY2VyZWFsfGVufDB8fDB8fHww'],
  ['fuztea',                          'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400&h=300&fit=crop&auto=format'],
  ['gaseosa 400ml',                   'https://images.unsplash.com/photo-1570864464343-e851141fb8e1?w=400&h=300&fit=crop&auto=format'],

  // ── HANASKA ──────────────────────────────────────────────────
  ['tigrillo mixto',      'https://www.qbolon.com/wp-content/uploads/2019/04/Tigrillos-esmeralde%C3%B1o.jpeg'],
  ['almuerzo del día',    'https://i.pinimg.com/736x/0f/b9/9f/0fb99f9218eafe6e89d920bc427df8f7.jpg'],
  ['bolón de queso',      'https://www.recetasnestle.com.ec/sites/default/files/srh_recipes/fb1073a76175fe59c4b1a5834cbc1440.jpg'],
  ['bolón mixto',         'https://i0.wp.com/recetaskwa.com/wp-content/uploads/2024/10/Miniatura-Bolon-Mixto-FB.jpeg?resize=1024%2C1024&ssl=1'],
  ['tortilla de verde',   'https://recetas123.net/wp-content/uploads/tortillas-verde.jpg'],
  ['desayuno completo',   'https://images.unsplash.com/photo-1528699633788-424224dc89b5?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8ZGVzYXl1bm98ZW58MHx8MHx8fDA%3D'],
  ['porción de torta',    'https://images.unsplash.com/photo-1517427294546-5aa121f68e8a?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTF8fHRvcnRhfGVufDB8fDB8fHww'],
  ['postre del día',      'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400&h=300&fit=crop&auto=format'],
  ['sanduche de carne',   'https://images.unsplash.com/photo-1700937244987-92488ab2ada5?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fHMlQzMlQTFuZHdpY2hlc3xlbnwwfHwwfHx8MA%3D%3D'],
  ['empanadas de verde',  'https://plus.unsplash.com/premium_photo-1668618295140-d75b9e73aecd?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTN8fGVtcGFuYWRhc3xlbnwwfHwwfHx8MA%3D%3D'],
  ['batido de fruta',     'https://images.unsplash.com/photo-1575159249868-df58bf5e09ec?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8YmF0aWRvJTIwZGUlMjBmcnV0YXxlbnwwfHwwfHx8MA%3D%3D'],
  ['café americano',      'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&h=300&fit=crop&auto=format'],

  // ── EL COLLEGE ───────────────────────────────────────────────
  ['almuerzo completo',       'https://i.ytimg.com/vi/KMfibpbnvIE/hq720.jpg?sqp=-oaymwEhCK4FEIIDSFryq4qpAxMIARUAAAAAGAElAADIQj0AgKJD&rs=AOn4CLARmI37HOKTkK7WkqxipMy9KworOg'],
  ['ensalada césar',          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&h=300&fit=crop&auto=format'],
  ['ensalada cesar',          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&h=300&fit=crop&auto=format'],
  ['sanduche de pollo',       'https://images.unsplash.com/photo-1716834092510-3be5db563920?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTF8fHNhbmR3aWNoJTIwcG9sbG98ZW58MHx8MHx8fDA%3D'],
  ['sanduche de jamón y queso','https://images.unsplash.com/photo-1553909489-cd47e0907980?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c2FuZHdpY2glMjBqYW1vbnxlbnwwfHwwfHx8MA%3D%3D'],
  ['desayuno americano',      'https://images.unsplash.com/photo-1504754524776-8f4f37790ca0?w=400&h=300&fit=crop&auto=format'],
  ['desayuno continental',    'https://plus.unsplash.com/premium_photo-1733342494312-b74cc27c4681?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTN8fGRlc2F5dW5vJTIwY29udGluZW50YWx8ZW58MHx8MHx8fDA%3D'],
  ['cheesecake',              'https://images.unsplash.com/photo-1524351199678-941a58a3df50?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Y2hlZXNlY2FrZXxlbnwwfHwwfHx8MA%3D%3D'],
  ['brownie',                 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'],
  ['ensalada de atún',        'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=300&fit=crop&auto=format'],
  ['bowl de frutas',          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400&h=300&fit=crop&auto=format'],
  ['batido en leche',         'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=400&h=300&fit=crop&auto=format'],
  ['jugo de naranja',         'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8anVnbyUyMGRlJTIwbmFyYW5qYXxlbnwwfHwwfHx8MA%3D%3D'],
  ['té helado',               'https://images.unsplash.com/photo-1499961024600-ad094db305cc?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OHx8dGUlMjBoZWxhZG98ZW58MHx8MHx8fDA%3D'],

  // ── PIEDRA NEGRA ─────────────────────────────────────────────
  ['desayuno criollo',        'https://www.loscebichesdelaruminahui.com/wp-content/uploads/2018/01/desayuno-costeno.jpg'],
  ['humita tradicional',      'https://cdn7.kiwilimon.com/recetaimagen/38596/640x640/49565.jpg.webp'],
  ['humita con queso',        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTuuIxwM32PJ9pOG7RekoEv2hcG_NQwyYChSQ&s'],
  ['tamal de pollo',          'https://images.aws.nestle.recipes/original/702c8bd98ea2d072b91bf4df92a67c4e_tamal_de_pollo-12-min.jpg'],
  ['tamal de cerdo',          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRr2JqZCIcz-jDG3b4TBrzy2tHEcYRWbqpApA&s'],
  ['desayuno piedra negra',   'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSWpuyqPNjWXOPVUOPgqcEHJDev7XWi8WsWyQ&s'],
  ['sánduche mixto',          'https://recetasdecocina.elmundo.es/wp-content/uploads/2024/01/sandwich-mixto.jpg'],
  ['sanduche mixto',          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&h=300&fit=crop&auto=format'],
  ['porción de frutas',       'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cG9yY2lvbiUyMGZydXRhc3xlbnwwfHwwfHx8MA%3D%3D'],
  ['bolón de chicharrón',     'https://media-cdn.tripadvisor.com/media/photo-s/1d/20/d4/e8/bolones-de-queso-chicharron.jpg'],
  ['café expreso doble',      'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400&h=300&fit=crop&auto=format'],
  ['expreso simple',          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400&h=300&fit=crop&auto=format'],
  ['té aromático',            'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8dGUlMjBhcm9tYXRpY298ZW58MHx8MHx8fDA%3D'],

  // ── Genéricos ─────────────────────────────────────────────────
  ['hamburguesa',   'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400&h=300&fit=crop&auto=format'],
  ['pizza',         'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400&h=300&fit=crop&auto=format'],
  ['arepa',         'https://images.unsplash.com/photo-1547592180-85f173990554?w=400&h=300&fit=crop&auto=format'],
  ['bolón',         'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=400&h=300&fit=crop&auto=format'],
  ['bolon',         'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=400&h=300&fit=crop&auto=format'],
  ['humita',        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400&h=300&fit=crop&auto=format'],
  ['tamal',         'https://images.unsplash.com/photo-1528207776546-365bb710ee93?w=400&h=300&fit=crop&auto=format'],
  ['empanada',      'https://images.unsplash.com/photo-1574894709920-11b28e7367e3?w=400&h=300&fit=crop&auto=format'],
  ['sanduche',      'https://images.unsplash.com/photo-1528736235302-52922df5c122?w=400&h=300&fit=crop&auto=format'],
  ['almuerzo',      'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&h=300&fit=crop&auto=format'],
  ['desayuno',      'https://images.unsplash.com/photo-1484723091739-30ad0248ae3a?w=400&h=300&fit=crop&auto=format'],
  ['postre',        'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400&h=300&fit=crop&auto=format'],
  ['ensalada',      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&h=300&fit=crop&auto=format'],
  ['jugo natural',  'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400&h=300&fit=crop&auto=format'],
  ['jugo',          'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400&h=300&fit=crop&auto=format'],
  ['batido',        'https://images.unsplash.com/photo-1553530979-fbb9e4aee36f?w=400&h=300&fit=crop&auto=format'],
  ['café',          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&h=300&fit=crop&auto=format'],
  ['cafe',          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&h=300&fit=crop&auto=format'],
  ['expreso',       'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400&h=300&fit=crop&auto=format'],
  ['té',            'https://images.unsplash.com/photo-1561336313-0bd5e0b27ec8?w=400&h=300&fit=crop&auto=format'],
  ['te ',           'https://images.unsplash.com/photo-1561336313-0bd5e0b27ec8?w=400&h=300&fit=crop&auto=format'],
  ['gaseosa',       'https://images.unsplash.com/photo-1570864464343-e851141fb8e1?w=400&h=300&fit=crop&auto=format'],
  ['agua con gas',  'https://media.istockphoto.com/id/451992561/es/foto/verter-agua-mineral-en-el-vidrio.jpg?s=612x612&w=0&k=20&c=8Y5qbdCtI2ZnHH5Ib6-v08LghxMgOk-L1URb-IAP42A='],
  ['agua sin gas',  'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?w=400&h=300&fit=crop&auto=format'],
  ['agua',          'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?w=400&h=300&fit=crop&auto=format'],
  ['yogurt',        'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400&h=300&fit=crop&auto=format'],
  ['frutas',        'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&h=300&fit=crop&auto=format'],
];

// Imágenes hero por restaurante (1200×400)
var HERO_IMGS = {
  'cargo':   'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=1200&h=400&fit=crop&auto=format',
  'college': 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=1200&h=400&fit=crop&auto=format',
  'hanaska': 'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=1200&h=400&fit=crop&auto=format',
  'piedra':  'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=1200&h=400&fit=crop&auto=format',
  'negra':   'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=1200&h=400&fit=crop&auto=format',
  'capi':    'https://images.unsplash.com/photo-1481931098730-318b6f776db0?w=1200&h=400&fit=crop&auto=format',
};

// Busca URL de imagen por alt text del producto
function getProductImg(altText) {
  var text = (altText || '').toLowerCase();
  for (var i = 0; i < FOOD_IMGS.length; i++) {
    if (text.indexOf(FOOD_IMGS[i][0]) !== -1) {
      return FOOD_IMGS[i][1];
    }
  }
  // Fallback genérico
  return 'https://images.unsplash.com/photo-1547592180-85f173990554?w=400&h=300&fit=crop&auto=format';
}

// ── Reemplazar imágenes picsum con fotos reales ───────────────
(function fixImages() {
  // Imágenes de los productos del menú
  document.querySelectorAll('.menu-item-h img').forEach(function(img) {
    var fallback = img.src; // picsum URL original como respaldo
    var newSrc = getProductImg(img.alt);
    img.onerror = function() { this.src = fallback; this.onerror = null; };
    img.src = newSrc;
  });
  // Imagen hero del restaurante
  var hero = document.querySelector('.rest-hero > img');
  if (hero) {
    var heroAlt = (hero.alt || '').toLowerCase();
    var heroUrl = null;
    for (var key in HERO_IMGS) {
      if (heroAlt.indexOf(key) !== -1) {
        heroUrl = HERO_IMGS[key];
        break;
      }
    }
    if (heroUrl) {
      var heroFallback = hero.src;
      hero.onerror = function() { this.src = heroFallback; this.onerror = null; };
      hero.src = heroUrl;
    }
  }
})();

// ── Guardar datos del producto en localStorage y navegar a detalle ──
function guardarDetalle(card) {
  var img = card.querySelector('.item-img img');
  localStorage.setItem('producto_detalle', JSON.stringify({
    nombre: card.querySelector('.item-name').textContent.trim(),
    precio: parseFloat(card.querySelector('.item-price').textContent.replace('$', '')),
    desc: card.querySelector('.item-desc').textContent.trim(),
    rest: window.REST_NOMBRE || 'Restaurante',
    rest_url: window.REST_PAGE || 'restaurante.html',
    rid: window.REST_ID || 0,
    img: img ? img.src : ''
  }));
}

// ── Agregar producto al carrito local ────────────────────────
function agregarProducto(btn) {
  var card    = btn.closest('.menu-item-h');
  var nombre  = card.querySelector('.item-name').textContent.trim();
  var precio  = parseFloat(card.querySelector('.item-price').textContent.replace('$', ''));
  var restId  = window.REST_ID   || 0;
  var restNom = window.REST_NOMBRE || 'Restaurante';
  // Generar item_id simple a partir del restId y nombre
  var item_id = restId * 1000 + Math.abs(nombre.split('').reduce(function(a, c) {
    return (a * 31 + c.charCodeAt(0)) & 0xffff;
  }, 0)) % 900;

  agregarAlCarritoLocal({ item_id: item_id, nombre: nombre, precio: precio,
                          restaurante_id: restId, restaurante_nombre: restNom });

  // Actualizar badge del carrito
  var badge = document.querySelector('.cart-badge');
  if (badge) {
    var total = getCarritoLocal().reduce(function(s, i) { return s + i.cantidad; }, 0);
    badge.textContent = total;
  }

  // Feedback visual en el botón
  var orig = btn.textContent;
  btn.textContent = '✓';
  btn.style.background = '#10b981';
  btn.style.color = '#fff';
  btn.disabled = true;
  setTimeout(function() {
    btn.textContent = orig;
    btn.style.background = '';
    btn.style.color = '';
    btn.disabled = false;
  }, 1200);
}

// ── Sidebar nav activo por scroll ─────────────────────────────
function _initSidebarObserver() {
  var sections = document.querySelectorAll('.menu-section');
  var navLinks = document.querySelectorAll('.sidebar-nav a');
  var observer = new IntersectionObserver(function(entries) {
    entries.forEach(function(entry) {
      if (entry.isIntersecting) {
        navLinks.forEach(function(link) { link.classList.remove('active'); });
        var active = document.querySelector('.sidebar-nav a[href="#' + entry.target.id + '"]');
        if (active) active.classList.add('active');
      }
    });
  }, { rootMargin: '-20% 0px -70% 0px' });
  sections.forEach(function(s) { observer.observe(s); });
}
_initSidebarObserver();

// ── Cargar menú dinámico desde API ────────────────────────────
(function initDynamicMenu() {
  var restId = window.REST_ID;
  if (!restId) return;
  var menuSections = document.getElementById('menu-sections');
  if (!menuSections) return; // página usa HTML estático

  var CAT_EMOJI = {
    'hamburguesas': '🍔', 'pizza': '🍕', 'arepas': '🫓', 'bebidas': '🥤',
    'desayunos': '🍳', 'almuerzos': '🍽️', 'bocaditos': '🥪', 'snacks': '🍿',
    'empanadas': '🥟', 'postres': '🍰', 'cafetería': '☕', 'comida rápida': '🍟',
    'waffles': '🧇', 'sándwiches': '🥪', 'sandwiches': '🥪',
    'humitas': '🫔', 'tamales': '🫔', 'tradicional': '🍲',
    'gordos': '🍔', 'combos': '🍱', 'almuerzos': '🍽️'
  };

  function getCatEmoji(cat) {
    var k = (cat || '').toLowerCase();
    for (var key in CAT_EMOJI) {
      if (k.indexOf(key) !== -1) return CAT_EMOJI[key];
    }
    return '🍴';
  }

  function slugify(s) {
    return (s || '').toLowerCase()
      .replace(/á/g,'a').replace(/é/g,'e').replace(/í/g,'i').replace(/ó/g,'o').replace(/ú/g,'u')
      .replace(/ñ/g,'n').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
  }

  fetch((typeof API_BASE !== 'undefined' ? API_BASE : 'http://localhost:8000') + '/api/tiendas/' + restId + '/menu')
    .then(function(r) { return r.json(); })
    .then(function(data) {
      var items = data.items || [];
      if (!items.length) {
        menuSections.innerHTML = '<p style="color:var(--text-muted);padding:2rem;">No hay productos disponibles.</p>';
        return;
      }

      // Group items by category preserving order
      var catMap = {};
      var catOrder = [];
      items.forEach(function(item) {
        var cat = item.categoria || 'Otros';
        if (!catMap[cat]) { catMap[cat] = []; catOrder.push(cat); }
        catMap[cat].push(item);
      });

      // Render sidebar nav
      var sidebarNav = document.querySelector('.sidebar-nav');
      if (sidebarNav) {
        sidebarNav.innerHTML = catOrder.map(function(cat, i) {
          var slug = slugify(cat);
          return '<a href="#' + slug + '"' + (i === 0 ? ' class="active"' : '') + '>' +
            '<span class="cat-emoji">' + getCatEmoji(cat) + '</span>' +
            '<span>' + cat + '</span>' +
            '<span class="cat-count">' + catMap[cat].length + '</span>' +
            '</a>';
        }).join('');
      }

      // Render menu sections
      menuSections.innerHTML = catOrder.map(function(cat) {
        var slug = slugify(cat);
        var count = catMap[cat].length;
        var itemsHtml = catMap[cat].map(function(item) {
          var imgSrc = item.imagen_url || getProductImg(item.nombre);
          var nombre = item.nombre.replace(/"/g, '&quot;');
          var fbImg = 'https://images.unsplash.com/photo-1547592180-85f173990554?w=400&h=300&fit=crop&auto=format';
          return '<a href="detalle.html" class="menu-item-h" onclick="guardarDetalle(this)">' +
            '<div class="item-img"><img src="' + imgSrc + '" alt="' + nombre + '" onerror="if(this.src!==\'' + fbImg + '\'){this.src=\'' + fbImg + '\';this.onerror=null;}"/></div>' +
            '<div class="item-info">' +
            '<div class="item-name">' + item.nombre + '</div>' +
            '<div class="item-desc">' + (item.descripcion || '') + '</div>' +
            '<div class="item-footer">' +
            '<span class="item-price">$' + parseFloat(item.precio).toFixed(2) + '</span>' +
            '<button class="add-btn" onclick="event.preventDefault();event.stopPropagation();agregarProducto(this)">+</button>' +
            '</div></div></a>';
        }).join('');
        return '<section class="menu-section" id="' + slug + '">' +
          '<div class="menu-section-header">' +
          '<span class="section-emoji">' + getCatEmoji(cat) + '</span>' +
          '<h2>' + cat + '</h2>' +
          '<span class="count">' + count + ' producto' + (count !== 1 ? 's' : '') + '</span>' +
          '</div>' +
          '<div class="menu-grid">' + itemsHtml + '</div>' +
          '</section>';
      }).join('');

      // Re-init observer now that sections exist
      _initSidebarObserver();

      // Apply URL ?q= filter if present
      var urlQ = new URLSearchParams(window.location.search).get('q');
      if (urlQ) {
        var navInput = document.getElementById('nav-search-input');
        if (navInput) navInput.value = urlQ;
        filtrarMenu(urlQ);
      }

      // Wire navbar search on restaurant pages
      var navInput = document.getElementById('nav-search-input');
      if (navInput) {
        navInput.addEventListener('input', function() { filtrarMenu(this.value); });
      }
    })
    .catch(function(e) { console.error('Error cargando menú:', e); });
})();

function filtrarMenu(q) {
  var term = (q || '').toLowerCase().trim();
  document.querySelectorAll('.menu-section').forEach(function(section) {
    var visible = 0;
    section.querySelectorAll('.menu-item-h').forEach(function(item) {
      var nombre = (item.querySelector('.item-name') || {}).textContent || '';
      var desc   = (item.querySelector('.item-desc') || {}).textContent || '';
      var match  = !term || (nombre + ' ' + desc).toLowerCase().indexOf(term) !== -1;
      item.style.display = match ? '' : 'none';
      if (match) visible++;
    });
    section.style.display = (!term || visible > 0) ? '' : 'none';
  });
}
