mixin ProductScreenLocale {
  static const productTitle = 'product_title';
  static const productDescription = 'product_description';
  static const organized = 'product_organized';
  static const heroTitle = 'product_hero_title';
  static const addProductSubtitle = 'product_add_subtitle';
  static const totalProducts = 'product_total_products';
  static const lowStockLabel = 'product_low_stock_label';
  static const uncategorized = 'product_uncategorized';
  static const navHome = 'product_nav_home';
  static const navProducts = 'product_nav_products';
  static const navInvoices = 'product_nav_invoices';
  static const navMore = 'product_nav_more';
  static const moreTitle = 'product_more_title';
  static const settings = 'product_settings';
  static const needHelp = 'product_need_help';

  static const productListEmpty = 'product_list_empty';
  static const addProduct = 'product_add';
  static const editProduct = 'product_edit';
  static const deleteProduct = 'product_delete';

  static const search = 'product_search';
  static const searchPlaceholder = 'product_search_placeholder';
  static const searchNoResult = 'product_search_no_result';

  static const productName = 'product_name';
  static const productNamePlaceholder = 'product_name_placeholder';
  static const productNameError = 'product_name_error';

  static const productCode = 'product_code';
  static const productCodePlaceholder = 'product_code_placeholder';
  static const codeAlreadyExist = 'product_code_already_exist';

  static const barcode = 'product_barcode';
  static const barcodePlaceholder = 'product_barcode_placeholder';
  static const barcodeAlreadyExist =
      'product_barcode_already_exist'; // 👈 Added key

  static const barcodeScan = 'product_barcode_scan';
  static const barcodeScanning = 'product_barcode_scanning';
  static const barcodeScanSuccess = 'product_barcode_scan_success';
  static const barcodeScanFailed = 'product_barcode_scan_failed';

  static const description = 'product_description_field';
  static const descriptionPlaceholder = 'product_description_placeholder';

  static const photoUrl = 'product_photo_url';
  static const photoUrlPlaceholder = 'product_photo_url_placeholder';

  static const productPrice = 'product_price';
  static const productPricePlaceholder = 'product_price_placeholder';
  static const productPriceError = 'product_price_error';

  static const productCostPrice = 'product_cost_price';
  static const productCostPricePlaceholder = 'product_cost_price_placeholder';

  static const productStock = 'product_stock';
  static const productStockPlaceholder = 'product_stock_placeholder';
  static const productStockError = 'product_stock_error';

  static const minStock = 'product_min_stock';
  static const minStockPlaceholder = 'product_min_stock_placeholder';

  static const isActive = 'product_is_active';

  static const lowStockEmpty = 'low_stock_empty';
  static const lowStockStock = 'low_stock_stock';
  static const lowStockMin = 'low_stock_min';

  static const save = 'product_save';
  static const saveEdit = 'product_save_edit';
  static const saving = 'product_saving';
  static const unsavedChanges = 'product_unsaved_changes';
  static const cancel = 'product_cancel';

  static const success = 'product_success';
  static const error = 'product_error';

  static const productCreated = 'product_created';
  static const productUpdated = 'product_updated';
  static const productDeleted = 'product_deleted';
  static const productEditSaved = 'product_edit_saved';

  static const productNotFound = 'product_not_found';

  static const getExcel = 'product_get_excel';
  static const uploadExcel = 'product_upload_excel';

  static const downloading = 'product_downloading';
  static const uploading = 'product_uploading';

  static const downloadComplete = 'product_download_complete';
  static const uploadComplete = 'product_upload_complete';

  static const downloadFailed = 'product_download_failed';
  static const uploadFailed = 'product_upload_failed';

  static const productExcelDownloaded = 'product_excel_downloaded';
  static const productExcelUploaded = 'product_excel_uploaded';

  static const storagePermissionRequired =
      'product_storage_permission_required';

  static const downloadUrlUnavailable = 'product_download_url_unavailable';

  static const savedTo = 'product_saved_to';
  static const openFilesApp = 'product_open_files_app';
  static const fileSavedSuccessfully = 'product_file_saved_successfully';

  static const couldNotOpenFolder = 'product_could_not_open_folder';
  static const viewLocation = 'product_view_location';
  static const openFolder = 'product_open_folder';

  static const EN = {
    productTitle: 'Products',
    productDescription: 'Manage your products here',
    organized: 'A LITTLE MORE ORGANIZED',
    heroTitle: 'A place for every\nproduct.',
    addProductSubtitle: 'The right details make all the difference.',
    totalProducts: 'total products',
    lowStockLabel: 'low stock',
    uncategorized: 'Uncategorized',
    navHome: 'Home',
    navProducts: 'Products',
    navInvoices: 'Invoices',
    navMore: 'More',
    moreTitle: 'A little more.',
    settings: 'Settings',
    needHelp: 'Need a little help?',

    productListEmpty: 'No products found',
    addProduct: 'Add Product',
    editProduct: 'Edit Product',
    deleteProduct: 'Delete Product',

    search: 'Search',
    searchPlaceholder: 'Search by name, code or barcode',
    searchNoResult: 'No matching products found',

    productName: 'Name',
    productNamePlaceholder: 'Enter product name',
    productNameError: 'Product name is required',

    productCode: 'Code',
    productCodePlaceholder: 'Enter product code',
    codeAlreadyExist: 'Product code already exists',

    barcode: 'Barcode',
    barcodePlaceholder: 'Enter barcode',
    barcodeAlreadyExist:
        'Barcode already exists', // 👈 Added English translation

    barcodeScan: 'Scan Barcode',
    barcodeScanning: 'Scanning barcode...',
    barcodeScanSuccess: 'Barcode scanned successfully',
    barcodeScanFailed: 'Failed to scan barcode',

    description: 'Description',
    descriptionPlaceholder: 'Enter product description',

    photoUrl: 'Photo',
    photoUrlPlaceholder: 'Enter image URL',

    productPrice: 'Price',
    productPricePlaceholder: 'Enter price',
    productPriceError: 'Price is required',

    productCostPrice: 'Cost Price',
    productCostPricePlaceholder: 'Enter cost price',

    productStock: 'Stock',
    productStockPlaceholder: 'Enter stock quantity',
    productStockError: 'Stock is required',

    minStock: 'Minimum Stock',
    minStockPlaceholder: 'Enter minimum stock',

    isActive: 'Active',

    lowStockEmpty: 'No low stock items',
    lowStockStock: 'Stock',
    lowStockMin: 'Min',

    save: 'Save',
    saveEdit: 'Save Changes',
    saving: 'Saving...',
    unsavedChanges: 'You have unsaved changes',
    cancel: 'Cancel',

    success: 'Success',
    error: 'Error',

    productCreated: 'Product created successfully',
    productUpdated: 'Product updated successfully',
    productDeleted: 'Product deleted successfully',
    productEditSaved: 'Product changes saved successfully',

    productNotFound: 'Product not found',

    getExcel: 'Get Excel',
    uploadExcel: 'Upload Excel',

    downloading: 'Downloading...',
    uploading: 'Uploading...',

    downloadComplete: 'Download Complete',
    uploadComplete: 'Upload Complete',

    downloadFailed: 'Download Failed',
    uploadFailed: 'Upload Failed',

    productExcelDownloaded:
        'Product Excel file has been downloaded successfully.',

    productExcelUploaded:
        'Product Excel file has been uploaded and processed successfully.',

    storagePermissionRequired: 'Storage permission is required to download.',

    downloadUrlUnavailable: 'Download URL is not available.',

    savedTo: 'Saved to',
    openFilesApp: 'Open via Files app',
    fileSavedSuccessfully: 'File saved successfully',

    couldNotOpenFolder: 'Could not open folder',
    viewLocation: 'View Location',
    openFolder: 'Open Folder',
  };

  static const MM = {
    productTitle: 'ကုန်ပစ္စည်း',
    productDescription: 'ကုန်ပစ္စည်းများကို ဒီနေရာတွင် စီမံခန့်ခွဲနိုင်ပါသည်',
    organized: 'ပိုမို စနစ်တကျ စီမံရန်',
    heroTitle: 'ကုန်ပစ္စည်းတိုင်းအတွက်\nနေရာတစ်ခု',
    addProductSubtitle: 'မှန်ကန်သော အချက်အလက်များဖြင့် စနစ်တကျ စီမံပါ။',
    totalProducts: 'ကုန်ပစ္စည်း စုစုပေါင်း',
    lowStockLabel: 'လက်ကျန်နည်း',
    uncategorized: 'အမျိုးအစား မသတ်မှတ်ရသေးပါ',
    navHome: 'ပင်မ',
    navProducts: 'ကုန်ပစ္စည်း',
    navInvoices: 'ဘောင်ချာ',
    navMore: 'အခြား',
    moreTitle: 'နောက်ထပ် လုပ်ဆောင်ချက်များ',
    settings: 'ဆက်တင်များ',
    needHelp: 'အကူအညီ လိုအပ်ပါသလား',

    productListEmpty: 'ကုန်ပစ္စည်း မတွေ့ပါ',
    addProduct: 'အသစ်ထည့်',
    editProduct: 'ကုန်ပစ္စည်း ပြင်ဆင်မည်',
    deleteProduct: 'ကုန်ပစ္စည်း ဖျက်မည်',

    search: 'ရှာဖွေရန်.....',
    searchPlaceholder: 'အမည်၊ ကုဒ် သို့မဟုတ် ဘားကုဒ်ဖြင့် ရှာဖွေပါ',
    searchNoResult: 'ကိုက်ညီသော ကုန်ပစ္စည်း မတွေ့ပါ',

    productName: 'အမည်',
    productNamePlaceholder: 'ကုန်ပစ္စည်းအမည် ထည့်ပါ',
    productNameError: 'ကုန်ပစ္စည်းအမည် လိုအပ်ပါသည်',

    productCode: 'ကုဒ်',
    productCodePlaceholder: 'ကုန်ပစ္စည်း ကုဒ် ထည့်ပါ',
    codeAlreadyExist: 'ကုန်ပစ္စည်းကုဒ် ရှိပြီးသားဖြစ်ပါသည်',

    barcode: 'ဘားကုဒ်',
    barcodePlaceholder: 'ဘားကုဒ် ထည့်ပါ',
    barcodeAlreadyExist:
        'ဘားကုဒ် ရှိပြီးသားဖြစ်ပါသည်', // 👈 Added Burmese translation

    barcodeScan: 'ဘားကုဒ် စကင်ဖတ်မည်',
    barcodeScanning: 'ဘားကုဒ် စကင်ဖတ်နေသည်...',
    barcodeScanSuccess: 'ဘားကုဒ်ကို အောင်မြင်စွာ စကင်ဖတ်ပြီးပါပြီ',
    barcodeScanFailed: 'ဘားကုဒ် စကင်ဖတ်၍ မအောင်မြင်ပါ',

    description: 'ဖော်ပြချက်',
    descriptionPlaceholder: 'ကုန်ပစ္စည်း ဖော်ပြချက် ထည့်ပါ',

    photoUrl: 'ဓာတ်ပုံ',
    photoUrlPlaceholder: 'ဓာတ်ပုံ ထည့်ပါ',

    productPrice: 'စျေးနှုန်း',
    productPricePlaceholder: 'စျေးနှုန်း ထည့်ပါ',
    productPriceError: 'စျေးနှုန်း လိုအပ်ပါသည်',

    productCostPrice: 'ရင်းနှီးစျေး',
    productCostPricePlaceholder: 'ရင်းနှီးစျေး ထည့်ပါ',

    productStock: 'အရေအတွက်',
    productStockPlaceholder: 'အရေအတွက် ထည့်ပါ',
    productStockError: 'အရေအတွက် လိုအပ်ပါသည်',

    minStock: 'အနည်းဆုံး အရေအတွက်',
    minStockPlaceholder: 'အနည်းဆုံး အရေအတွက် ထည့်ပါ',

    isActive: 'အသုံးပြုနေသည်',

    lowStockEmpty: 'စတော့လျော့နေသော ကုန်ပစ္စည်း မရှိပါ',
    lowStockStock: 'လက်ကျန်',
    lowStockMin: 'အနည်းဆုံး',

    save: 'သိမ်းမည်',
    saveEdit: 'ပြောင်းလဲမှုများကို သိမ်းမည်',
    saving: 'သိမ်းဆည်းနေသည်...',
    unsavedChanges: 'မသိမ်းရသေးသော ပြောင်းလဲမှုများ ရှိပါသည်',
    cancel: 'မလုပ်တော့ပါ',

    success: 'အောင်မြင်ပါသည်',
    error: 'မအောင်မြင်ပါ',

    productCreated: 'ကုန်ပစ္စည်း အောင်မြင်စွာ ဖန်တီးပြီးပါပြီ',
    productUpdated: 'ကုန်ပစ္စည်း အောင်မြင်စွာ ပြင်ဆင်ပြီးပါပြီ',
    productDeleted: 'ကုန်ပစ္စည်း ဖျက်ပြီးပါပြီ',
    productEditSaved:
        'ကုန်ပစ္စည်း ပြောင်းလဲမှုများကို အောင်မြင်စွာ သိမ်းဆည်းပြီးပါပြီ',

    productNotFound: 'ကုန်ပစ္စည်း မတွေ့ပါ',

    getExcel: 'Excel ရယူမည်',
    uploadExcel: 'Excel တင်မည်',

    downloading: 'ဒေါင်းလုဒ်လုပ်နေသည်...',
    uploading: 'တင်နေသည်...',

    downloadComplete: 'ဒေါင်းလုဒ် အောင်မြင်ပါသည်',
    uploadComplete: 'တင်ခြင်း အောင်မြင်ပါသည်',

    downloadFailed: 'ဒေါင်းလုဒ် မအောင်မြင်ပါ',
    uploadFailed: 'တင်ခြင်း မအောင်မြင်ပါ',

    productExcelDownloaded:
        'ကုန်ပစ္စည်း Excel ဖိုင်ကို အောင်မြင်စွာ ဒေါင်းလုဒ်လုပ်ပြီးပါပြီ။',

    productExcelUploaded:
        'ကုန်ပစ္စည်း Excel ဖိုင်ကို အောင်မြင်စွာ တင်ပြီး လုပ်ဆောင်ပြီးပါပြီ။',

    storagePermissionRequired:
        'ဒေါင်းလုဒ်လုပ်ရန် Storage ခွင့်ပြုချက် လိုအပ်ပါသည်။',

    downloadUrlUnavailable: 'ဒေါင်းလုဒ် URL မရရှိနိုင်ပါ။',

    savedTo: 'သိမ်းထားသောနေရာ',
    openFilesApp: 'Files App မှတစ်ဆင့် ဖွင့်နိုင်ပါသည်',
    fileSavedSuccessfully: 'ဖိုင်ကို အောင်မြင်စွာ သိမ်းဆည်းပြီးပါပြီ',

    couldNotOpenFolder: 'Folder ကို ဖွင့်၍မရပါ',
    viewLocation: 'သိမ်းထားသောနေရာ ကြည့်မည်',
    openFolder: 'Folder ဖွင့်မည်',
  };
}
