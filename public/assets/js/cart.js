/**
 * Shopping Cart Management for Al-Shatiri Building Materials Store
 */

(function () {
  const STORAGE_KEY = 'shatiri_cart_v1';
  const WHATSAPP_PHONE = '966573166318'; // Store official WhatsApp number

  function loadCart() {
    try {
      const data = localStorage.getItem(STORAGE_KEY);
      return data ? JSON.parse(data) : [];
    } catch (e) {
      console.error('Failed to load cart from storage:', e);
      return [];
    }
  }

  function saveCart(cart) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(cart));
      window.dispatchEvent(new CustomEvent('shatiri:cart-updated', { detail: { cart } }));
    } catch (e) {
      console.error('Failed to save cart to storage:', e);
    }
  }

  let cart = loadCart();

  function getCartItemKey(toolId, selectedColor, selectedSubToolId) {
    return `${toolId}_${selectedColor || ''}_${selectedSubToolId || ''}`;
  }

  function addItem(tool, quantity = 1, options = {}) {
    const color = options.color || null;
    const subTool = options.subTool || null;
    const subToolId = subTool ? (subTool.id || subTool.name) : null;
    const itemKey = getCartItemKey(tool.id, color, subToolId);

    const price = subTool && subTool.price ? parseFloat(subTool.price) : parseFloat(tool.price || 0);
    const image = (tool.images && tool.images.length > 0) ? tool.images[0] : (subTool && subTool.image ? subTool.image : 'assets/images/logo.png');

    const existingIndex = cart.findIndex(item => item.key === itemKey);

    if (existingIndex > -1) {
      cart[existingIndex].quantity += quantity;
    } else {
      cart.push({
        key: itemKey,
        toolId: tool.id,
        name: tool.name,
        price: price,
        image: image,
        currency: 'ر.س',
        quantity: quantity,
        selectedColor: color,
        selectedSubTool: subTool ? subTool.name : null,
        selectedSubToolId: subToolId,
        companyName: tool.companyName || ''
      });
    }

    saveCart(cart);
    return cart;
  }

  function updateQuantity(itemKey, delta) {
    const item = cart.find(i => i.key === itemKey);
    if (!item) return;

    item.quantity += delta;
    if (item.quantity <= 0) {
      removeItem(itemKey);
    } else {
      saveCart(cart);
    }
  }

  function removeItem(itemKey) {
    cart = cart.filter(i => i.key !== itemKey);
    saveCart(cart);
  }

  function clearCart() {
    cart = [];
    saveCart(cart);
  }

  function getCount() {
    return cart.reduce((total, item) => total + item.quantity, 0);
  }

  function getSubtotal() {
    return cart.reduce((total, item) => total + (item.price * item.quantity), 0);
  }

  function getTax() {
    return 0; // Tax included or 0
  }

  function getDeliveryFee() {
    return 0; // Calculated or free delivery inside area
  }

  function getGrandTotal() {
    return getSubtotal() + getTax() + getDeliveryFee();
  }

  /**
   * Format message and generate direct WhatsApp ordering URL
   */
  function generateWhatsAppUrl(customerInfo, orderId = '') {
    const rawTarget = (window.ShatiriApi && typeof window.ShatiriApi.getAdminWhatsappNumber === 'function')
      ? window.ShatiriApi.getAdminWhatsappNumber()
      : WHATSAPP_PHONE;
    const targetPhone = String(rawTarget || WHATSAPP_PHONE).replace(/\D/g, '') || WHATSAPP_PHONE;
    const itemsList = (customerInfo && Array.isArray(customerInfo.itemsSnapshot)) ? customerInfo.itemsSnapshot : cart;
    const totalAmount = (customerInfo && typeof customerInfo.totalSnapshot === 'number')
      ? customerInfo.totalSnapshot
      : getGrandTotal();

    let msg = `*طلب جديد من موقع الشاطري لمواد البناء* 🏗️📦\n`;
    if (orderId) {
      msg += `🆔 *رقم الطلب:* #${String(orderId).slice(0, 8)}\n`;
    }
    msg += `\n👤 *اسم العميل:* ${customerInfo.name || 'عميل المتجر'}\n`;
    msg += `📱 *رقم الهاتف:* ${customerInfo.phone || 'غير محدد'}\n`;
    msg += `📍 *المدينة / العنوان:* ${customerInfo.address || 'جدة'}\n`;
    if (customerInfo.notes) {
      msg += `📝 *ملاحظات:* ${customerInfo.notes}\n`;
    }
    msg += `\n*تفاصيل المنتجات:*\n`;

    itemsList.forEach((item, index) => {
      msg += `${index + 1}) *${item.name}*\n`;
      if (item.selectedSubTool) msg += `   - النوع: ${item.selectedSubTool}\n`;
      if (item.selectedColor) msg += `   - اللون: ${item.selectedColor}\n`;
      msg += `   - الكمية: ${item.quantity} × ${item.price.toFixed(2)} ر.س = ${(item.quantity * item.price).toFixed(2)} ر.س\n`;
    });

    msg += `\n💰 *الإجمالي الكلي:* ${totalAmount.toFixed(2)} ر.س\n`;
    msg += `\n_تم إرسال هذا الطلب عبر الموقع الإلكتروني_`;

    const encodedMsg = encodeURIComponent(msg);
    return `https://wa.me/${targetPhone}?text=${encodedMsg}`;
  }

  /**
   * Prepare order payload matching Firestore OrderModel in Flutter app
   */
  function prepareFirestoreOrderData(customerInfo) {
    const VALID_PAYMENTS = ['cashOnDelivery', 'bankTransfer', 'bankCard', 'tabbyTamara'];
    const rawPayment = String((customerInfo && customerInfo.paymentMethod) || 'cashOnDelivery').trim();
    const paymentMethod = rawPayment === 'pos'
      ? 'bankCard'
      : (VALID_PAYMENTS.includes(rawPayment) ? rawPayment : 'cashOnDelivery');
    const hexColorRegex = /^#?([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/;

    const items = cart.map((item, idx) => {
      const numericPrice = Number(item.price) || 0;
      const intQuantity = Math.max(1, parseInt(item.quantity, 10) || 1);
      const rawColor = typeof item.selectedColor === 'string' ? item.selectedColor.trim() : '';
      const validHexColors = rawColor && hexColorRegex.test(rawColor) ? [rawColor] : [];

      const mapped = {
        toolId: String(item.toolId || ''),
        productId: String(item.toolId || ''),
        name: String(item.name || 'منتج'),
        productName: String(item.name || 'منتج'),
        price: numericPrice,
        quantity: intQuantity,
        imageUrl: String(item.image || ''),
        productImage: String(item.image || ''),
        ownerId: 'mRVxBBKLaZVFsGb3Ne5ykZYJEWr1',
        location: String((customerInfo && customerInfo.address) || 'جدة'),
        currencyType: 'sar',
        category: {
          id: '',
          name: 'مواد بناء',
          image: '',
          order: 1,
          ownerId: 'mRVxBBKLaZVFsGb3Ne5ykZYJEWr1'
        },
        selectedColor: rawColor,
        selectedColors: validHexColors
      };
      if (item.selectedSubTool) {
        const subName = String(item.selectedSubTool).trim();
        if (subName) {
          mapped.selectedSubToolName = subName;
          mapped.selectedSubTool = {
            id: String(item.selectedSubToolId || `sub_${idx}`),
            name: subName,
            price: numericPrice,
            description: '',
            quantity: 0
          };
        }
      }
      return mapped;
    });

    return {
      userId: 'web_guest_' + Date.now(),
      customerName: customerInfo.name || '',
      customerPhone: customerInfo.phone || '',
      customerLocation: customerInfo.address || '',
      items: items,
      subtotal: getSubtotal(),
      tax: getTax(),
      deliveryFee: getDeliveryFee(),
      total: getGrandTotal(),
      paymentMethod: paymentMethod,
      currency: 'sar',
      timestamp: new Date().toISOString(),
      status: 'pending',
      confirmationNote: customerInfo.notes || 'طلب وارد من الموقع الإلكتروني'
    };
  }

  window.ShatiriCart = {
    getItems: () => cart,
    addItem,
    updateQuantity,
    removeItem,
    clearCart,
    getCount,
    getSubtotal,
    getTax,
    getDeliveryFee,
    getGrandTotal,
    generateWhatsAppUrl,
    prepareFirestoreOrderData
  };
})();
