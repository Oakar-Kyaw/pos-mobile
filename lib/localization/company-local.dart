mixin CompanyRegisterScreenLocal {
  static const companyTitle = 'company_title';
  static const companyDescription = 'company_description';

  static const companyCode = 'company_code';
  static const companyCodePlaceholder = 'company_code_placeholder';

  static const companyName = 'company_name';
  static const companyNamePlaceholder = 'company_name_placeholder';

  static const companyDescriptionPlaceholder =
      'company_description_placeholder';

  static const companyAddress = 'company_address';
  static const companyAddressPlaceholder = 'company_address_placeholder';
  static const companyBranchExists = 'company_branch_exists';
  static const branchName = 'branch_name';
  static const branchEmail = 'branch_email';
  static const branchPassword = 'branch_password';
  static const addBranch = 'add_branch';
  static const branches = 'branches';
  static const noBranches = 'no_branches';
  static const create = 'create';
  static const editBranch = 'edit_branch';
  static const deleteBranch = 'delete_branch';
  static const resetPassword = 'reset_password';
  static const branchPasswordPinError = 'branch_password_pin_error';
  static const branchPasswordHint = 'branch_password_hint';
  static const branchEmailInvalidError = 'branch_email_invalid_error';
  static const branchPhone = 'branch_phone';
  static const branchAddress = 'branch_address';

  static const companyEmail = 'company_email';
  static const companyEmailPlaceholder = 'company_email_placeholder';

  static const companyPassword = 'company_password';
  static const companyPasswordPlaceholder = 'company_password_placeholder';

  static const companyPhone = 'company_phone';
  static const companyPhonePlaceholder = 'company_phone_placeholder';

  static const companyButton = 'company_button';
  static const companyAction = 'company_action';

  static const country = 'company_country';
  static const subscriptionEndDate = 'company_subscription_end_date';
  static const editCompany = 'company_edit';
  static const trial = 'company_trial';
  static const notAvailable = 'company_not_available';
  static const error = 'company_error';
  static const alreadyExists = 'company_already_exists';

  static const requiredError = 'required_error';
  static const emailInvalidError = 'email_invalid_error';
  static const phoneInvalidError = 'phone_invalid_error';
  static const passwordRequiredError = 'password_required_error';

  static const createdSuccess = 'created_success';
  static const createFailed = 'create_failed';
  static const serverError = 'server_error';

  static const EN = {
    companyTitle: 'Company',
    companyDescription: 'Please create your company profile',

    companyCode: 'Company Code',
    companyCodePlaceholder: 'E.g., C001, C002',

    companyName: 'Company Name',
    companyNamePlaceholder: 'E.g., ABC Corp, XYZ Ltd',

    companyAddress: 'Address',
    companyAddressPlaceholder: 'E.g., No. 123, Main Street, City',
    companyBranchExists: 'Branch exists',
    branchName: 'Branch Name',
    branchEmail: 'Branch Email',
    branchPassword: 'Branch Password',
    addBranch: 'Add Branch',
    branches: 'Branches',
    noBranches: 'No branches found',
    create: 'Create',
    editBranch: 'Edit Branch',
    deleteBranch: 'Delete Branch',
    resetPassword: 'Reset Password',
    branchPasswordPinError:
        'Password must be at least 8 characters with one uppercase letter, one number, and one special character',
    branchPasswordHint:
        'At least 8 characters\n* One uppercase letter\n* One number\n* One special character (e.g. @)\nExample: P@ssword1',
    branchEmailInvalidError: 'Please enter a valid branch email address',
    branchPhone: 'Branch Phone',
    branchAddress: 'Branch Address',

    companyEmail: 'Email',
    companyEmailPlaceholder: 'E.g., info@company.com',

    companyPassword: 'Password',
    companyPasswordPlaceholder: 'Enter your password',

    companyPhone: 'Phone',
    companyPhonePlaceholder: 'E.g., +95 9 123 456 789',

    companyButton: 'Add',
    companyAction: 'Actions',

    country: 'Country',
    subscriptionEndDate: 'Subscription End Date',
    editCompany: 'Edit Company',
    trial: 'TRIAL',
    notAvailable: 'N/A',
    error: 'Error',
    alreadyExists: 'Company with this email, name, or phone already exists',

    requiredError: 'This field is required',
    emailInvalidError: 'Please enter a valid email address',
    phoneInvalidError: 'Please enter a valid phone number',
    passwordRequiredError: 'Password is required',

    createdSuccess: 'Company created successfully',
    createFailed: 'Failed to create company',
    serverError: 'Server error occurred, please try again',
  };

  static const MM = {
    companyTitle: 'ကုမ္ပဏီ',
    companyDescription: 'ကျေးဇူးပြု၍ သင့်ကုမ္ပဏီကို ဖန်တီးပါ',

    companyCode: 'ကုမ္ပဏီကုဒ်',
    companyCodePlaceholder: 'ဥပမာ၊ C001, C002',

    companyName: 'ကုမ္ပဏီအမည်',
    companyNamePlaceholder: 'ဥပမာ၊ ABC Corp, XYZ Ltd',

    companyAddress: 'လိပ်စာ',
    companyAddressPlaceholder: 'ဥပမာ၊ အမှတ် 123၊ မိန်းလမ်း၊ မြို့',
    companyBranchExists: 'ဆိုင်ခွဲ ရှိသည်',
    branchName: 'ဆိုင်ခွဲအမည်',
    branchEmail: 'ဆိုင်ခွဲအီးမေးလ်',
    branchPassword: 'ဆိုင်ခွဲစကားဝှက်',
    addBranch: 'ဆိုင်ခွဲထည့်မည်',
    branches: 'ဆိုင်ခွဲများ',
    noBranches: 'ဆိုင်ခွဲမရှိပါ',
    create: 'ဖန်တီးမည်',
    editBranch: 'ဆိုင်ခွဲပြင်ဆင်မည်',
    deleteBranch: 'ဆိုင်ခွဲဖျက်မည်',
    resetPassword: 'စကားဝှက်ပြန်လည်သတ်မှတ်မည်',
    branchPasswordPinError:
        'စကားဝှက်တွင် အနည်းဆုံး အက္ခရာ ၈ လုံး၊ အက္ခရာအကြီး ၁ လုံး၊ ဂဏန်း ၁ လုံးနှင့် အထူးအက္ခရာ ၁ လုံး ပါရပါမည်',
    branchPasswordHint:
        'အက္ခရာ ၈ လုံးနှင့်အထက်\n* အက္ခရာအကြီး ၁ လုံး\n* ဂဏန်း ၁ လုံး\n* အထူးအက္ခရာ ၁ လုံး (ဥပမာ @)\nဥပမာ - P@ssword1',
    branchEmailInvalidError: 'မှန်ကန်သော ဆိုင်ခွဲအီးမေးလ်ကို ထည့်ပါ',
    branchPhone: 'ဆိုင်ခွဲဖုန်း',
    branchAddress: 'ဆိုင်ခွဲလိပ်စာ',

    companyEmail: 'အီးမေးလ်',
    companyEmailPlaceholder: 'ဥပမာ၊ info@company.com',

    companyPassword: 'စကားဝှက်',
    companyPasswordPlaceholder: 'သင့်စကားဝှက်ကို ထည့်ပါ',

    companyPhone: 'ဖုန်းနံပါတ်',
    companyPhonePlaceholder: 'ဥပမာ၊ +95 9 123 456 789',

    companyButton: 'ထည့်ရန်',
    companyAction: 'လုပ်ဆောင်ချက်များ',

    country: 'နိုင်ငံ',
    subscriptionEndDate: 'စာရင်းသွင်းမှု ကုန်ဆုံးမည့်ရက်',
    editCompany: 'ကုမ္ပဏီ ပြင်ဆင်မည်',
    trial: 'အစမ်းသုံး',
    notAvailable: 'မရှိပါ',
    error: 'အမှား',
    alreadyExists:
        'ဤအီးမေးလ်၊ ကုမ္ပဏီအမည် သို့မဟုတ် ဖုန်းနံပါတ်ဖြင့် ကုမ္ပဏီရှိပြီးသားဖြစ်ပါသည်',

    requiredError: 'ဤအချက်အလက်ကို မဖြစ်မနေ ထည့်သွင်းရပါမည်',
    emailInvalidError: 'မှန်ကန်သော အီးမေးလ်လိပ်စာကို ထည့်ပါ',
    phoneInvalidError: 'မှန်ကန်သော ဖုန်းနံပါတ်ကို ထည့်ပါ',
    passwordRequiredError: 'စကားဝှက်ကို မဖြစ်မနေ ထည့်ရပါမည်',

    createdSuccess: 'ကုမ္ပဏီကို အောင်မြင်စွာ ဖန်တီးပြီးပါပြီ',
    createFailed: 'ကုမ္ပဏီ ဖန်တီးမှု မအောင်မြင်ပါ',
    serverError: 'ဆာဗာမှ အမှား ဖြစ်ပွားနေသည်၊ နောက်မှ ပြန်ကြိုးစားပါ',
  };
}
