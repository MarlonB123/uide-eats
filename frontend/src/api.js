// ============================================================
// UIDE Eats – api.js
// Capa de comunicación entre el frontend y la API REST
// Centraliza todas las llamadas HTTP, el manejo de sesión
// y el carrito en localStorage
// ============================================================

// URL base del backend (local para defensa)
const API_BASE = 'http://localhost:8000';

// ── Sesión (localStorage) ─────────────────────────────────────
// Token JWT y datos del usuario se guardan localmente al hacer login
function getToken()    { return localStorage.getItem('uide_token'); }
function setToken(t)   { localStorage.setItem('uide_token', t); }
function getUsuario()  { return JSON.parse(localStorage.getItem('uide_usuario') || 'null'); }
function setUsuario(u) { localStorage.setItem('uide_usuario', JSON.stringify(u)); }
function logout()      { localStorage.removeItem('uide_token'); localStorage.removeItem('uide_usuario'); }
function estaLogueado(){ return !!getToken(); }

// ── Fetch centralizado con token automático ───────────────────
// Agrega el header Authorization a todas las peticiones si hay sesión activa
// Lanza un error con el mensaje del backend si la respuesta no es OK
async function apiFetch(url, options = {}) {
  const token = getToken();
  const headers = { 'Content-Type': 'application/json', ...(options.headers || {}) };
  if (token) headers['Authorization'] = 'Bearer ' + token;

  const res = await fetch(url, { ...options, headers });
  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    const msg = data.detail || data.error || `Error ${res.status}`;
    throw new Error(msg);
  }
  return data;
}

// ── Autenticación ─────────────────────────────────────────────
// Login: guarda token y datos del usuario en localStorage
async function apiLogin(email, password) {
  const data = await apiFetch(`${API_BASE}/api/auth/login`, {
    method: 'POST',
    body: JSON.stringify({ email, password }),
  });
  setToken(data.token);
  setUsuario(data.usuario);
  return data;
}

// Registro: crea cuenta y guarda sesión automáticamente
async function apiRegister(nombre, email, password, rol_id, cedula) {
  const body = { nombre, email, password, rol_id: rol_id || 1 };
  if (cedula) body.cedula = cedula;
  const data = await apiFetch(`${API_BASE}/api/auth/register`, {
    method: 'POST',
    body: JSON.stringify(body),
  });
  setToken(data.token);
  setUsuario(data.usuario);
  return data;
}

// ── Pedidos ───────────────────────────────────────────────────
// Envía el pedido al backend con ítems, método de pago y dirección
async function apiCrearPedido(usuarioId, items, metodoPago, direccion, notas) {
  return apiFetch(`${API_BASE}/api/pedidos`, {
    method: 'POST',
    body: JSON.stringify({
      usuario_id:        usuarioId,
      items:             items,
      metodo_pago:       metodoPago || 'efectivo',
      direccion_entrega: direccion  || 'Campus UIDE',
      notas:             notas      || null,
    }),
  });
}

async function apiGetMisPedidos(usuarioId) {
  return apiFetch(`${API_BASE}/api/pedidos?usuario_id=${usuarioId}`);
}

async function apiGetPedido(id) {
  return apiFetch(`${API_BASE}/api/pedidos/${id}`);
}

// ── Perfil de usuario ─────────────────────────────────────────
async function apiGetPerfil(usuarioId) {
  return apiFetch(`${API_BASE}/api/usuarios/${usuarioId}`);
}

async function apiActualizarPerfil(usuarioId, datos) {
  return apiFetch(`${API_BASE}/api/usuarios/${usuarioId}`, {
    method: 'PUT',
    body: JSON.stringify(datos),
  });
}

// ── Carrito local (localStorage) ──────────────────────────────
// El carrito no se guarda en la BD; vive en el navegador hasta confirmar el pedido
function getCarritoLocal() {
  return JSON.parse(localStorage.getItem('uide_carrito') || '[]');
}
function setCarritoLocal(items) {
  localStorage.setItem('uide_carrito', JSON.stringify(items));
}

// Agrega un producto al carrito; si ya existe, aumenta la cantidad
function agregarAlCarritoLocal(item) {
  var carrito = getCarritoLocal();
  var idx = carrito.findIndex(function(i) {
    return i.item_id === item.item_id && i.restaurante_id === item.restaurante_id;
  });
  if (idx >= 0) {
    carrito[idx].cantidad += 1;
  } else {
    carrito.push({
      item_id:           item.item_id,
      nombre:            item.nombre,
      precio:            item.precio,
      cantidad:          1,
      restaurante_id:    item.restaurante_id,
      restaurante_nombre:item.restaurante_nombre,
    });
  }
  setCarritoLocal(carrito);
}
function eliminarDelCarritoLocal(itemId) {
  setCarritoLocal(getCarritoLocal().filter(function(i) { return i.item_id !== itemId; }));
}
function vaciarCarritoLocal() {
  localStorage.removeItem('uide_carrito');
}

// Guarda el último pedido confirmado para mostrarlo en la página de seguimiento
function guardarUltimoPedido(pedido) {
  localStorage.setItem('uide_ultimo_pedido', JSON.stringify(pedido));
}
function getUltimoPedido() {
  return JSON.parse(localStorage.getItem('uide_ultimo_pedido') || 'null');
}

// ── Repartidor ────────────────────────────────────────────────
async function apiPedidosDisponibles() {
  return apiFetch(`${API_BASE}/api/repartidor/pedidos-disponibles`);
}
// Tomar un pedido disponible; el SP protege contra doble asignación
async function apiTomarPedido(id) {
  return apiFetch(`${API_BASE}/api/repartidor/pedidos/${id}/tomar`, { method: 'POST' });
}
async function apiRepartidorEstado(id, estado) {
  return apiFetch(`${API_BASE}/api/repartidor/pedidos/${id}/estado`, {
    method: 'PUT',
    body: JSON.stringify({ estado }),
  });
}
async function apiMisEntregas() {
  return apiFetch(`${API_BASE}/api/repartidor/mis-entregas`);
}

// ── Admin restaurante ─────────────────────────────────────────
async function apiRestAdminPedidos() {
  return apiFetch(`${API_BASE}/api/rest-admin/pedidos`);
}
async function apiRestAdminEstado(id, estado) {
  return apiFetch(`${API_BASE}/api/rest-admin/pedidos/${id}/estado`, {
    method: 'PUT',
    body: JSON.stringify({ estado }),
  });
}
async function apiRestAdminProductos() {
  return apiFetch(`${API_BASE}/api/rest-admin/productos`);
}
async function apiRestAdminActualizarProducto(id, datos) {
  return apiFetch(`${API_BASE}/api/rest-admin/productos/${id}`, {
    method: 'PUT',
    body: JSON.stringify(datos),
  });
}
async function apiRestAdminCrearProducto(datos) {
  return apiFetch(`${API_BASE}/api/rest-admin/productos`, {
    method: 'POST',
    body: JSON.stringify(datos),
  });
}

// Cambia el rol del usuario a repartidor y actualiza el token en localStorage
async function apiConvertirRepartidor(usuarioId, cedula) {
  const data = await apiFetch(`${API_BASE}/api/usuarios/${usuarioId}/convertir-repartidor`, {
    method: 'POST',
    body: JSON.stringify({ cedula }),
  });
  setToken(data.token);
  setUsuario(data.usuario);
  return data;
}

// ── Helpers de navegación por rol ────────────────────────────
function getRolUsuario() {
  var u = getUsuario();
  return u ? (u.rol_id || 1) : null;
}

// Redirige al panel correspondiente según el rol del usuario autenticado
function redirigirPorRol() {
  var rol = getRolUsuario();
  if (rol === 2) { window.location.href = 'repartidor.html'; return; }
  if (rol === 3) { window.location.href = 'admin.html'; return; }
  if (rol === 4) { window.location.href = 'admin-restaurante.html'; return; }
  window.location.href = 'index.html';
}

// ── Inicialización del navbar ─────────────────────────────────
// Muestra el nombre del usuario y el conteo del carrito en la barra de navegación
function _initNavbar() {
  var usuario = getUsuario();
  var loginBtn = document.querySelector('.nav-actions a[href="login.html"]');
  if (loginBtn && usuario) {
    var nombre = usuario.nombre ? usuario.nombre.split(' ')[0] : 'Mi cuenta';
    loginBtn.textContent = '👤 ' + nombre;
    loginBtn.href = 'usuario.html';
  }
  var cartBadge = document.querySelector('.cart-badge');
  if (cartBadge) {
    var carrito = getCarritoLocal();
    var total = carrito.reduce(function(s, i) { return s + i.cantidad; }, 0);
    cartBadge.textContent = total > 0 ? total : '0';
  }
}
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', _initNavbar);
} else {
  _initNavbar();
}
