import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  bool get isRtl => locale.languageCode == 'ar';

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // General / Brand
      'appName': 'DevOpsFlow',
      'appTagline': 'CI/CD Pipeline & Deployment Monitoring',
      'search': 'Search...',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'confirm': 'Confirm',
      'refresh': 'Refresh',
      'viewAll': 'View All',
      'close': 'Close',
      'retry': 'Retry',
      'loading': 'Loading...',
      'empty': 'No data found',
      'all': 'All',
      'status': 'Status',
      'filter': 'Filter',
      'actions': 'Actions',
      'success': 'Success',
      'failed': 'Failed',
      'running': 'Running',
      'pending': 'Pending',
      'cancelled': 'Cancelled',
      'created': 'Created',
      'updated': 'Updated',

      // Navigation & Drawer
      'dashboard': 'Dashboard',
      'projects': 'Projects',
      'pipelines': 'Pipelines',
      'deployments': 'Deployments',
      'activity': 'Activity',
      'notifications': 'Notifications',
      'profile': 'Profile',
      'settings': 'Settings',
      'about': 'About DevOpsFlow',
      'signOut': 'Sign Out',
      'signOutConfirmTitle': 'Sign Out?',
      'signOutConfirmMsg': 'Are you sure you want to sign out from DevOpsFlow?',

      // Auth screens
      'welcomeBack': 'Welcome back',
      'signInSubtitle': 'Monitor your CI/CD pipelines anytime, anywhere',
      'createAccount': 'Create Account',
      'signUpSubtitle': 'Start monitoring your pipelines and deployments today',
      'email': 'Email Address',
      'password': 'Password',
      'confirmPassword': 'Confirm Password',
      'fullName': 'Full Name',
      'signIn': 'Sign In',
      'signUp': 'Sign Up',
      'signInWithGoogle': 'Continue with Google',
      'forgotPassword': 'Forgot Password?',
      'forgotPasswordSubtitle': 'Enter your email to receive a password reset link',
      'sendResetLink': 'Send Reset Link',
      'alreadyHaveAccount': 'Already have an account? Sign In',
      'dontHaveAccount': "Don't have an account? Sign Up",
      'resetEmailSent': 'Password reset link sent to your email',
      'fieldRequired': 'This field is required',
      'invalidEmail': 'Please enter a valid email address',
      'passwordTooShort': 'Password must be at least 6 characters',
      'passwordsDoNotMatch': 'Passwords do not match',

      // Dashboard
      'greeting': 'Hello,',
      'dashboardSummary': 'Pipeline & Deployment Overview',
      'totalProjects': 'Projects',
      'totalPipelines': 'Total Pipelines',
      'successRate': 'Success Rate',
      'failedPipelines': 'Failed',
      'runningPipelines': 'Running',
      'successfulPipelines': 'Successful',
      'recentPipelines': 'Recent Pipeline Runs',
      'recentDeployments': 'Recent Deployments',
      'activityTrend': 'Activity Overview (Last 7 Days)',
      'triggerPipelineQuick': 'Trigger Pipeline',

      // Projects
      'newProject': 'New Project',
      'createProjectTitle': 'Create New Project',
      'projectName': 'Project Name',
      'projectDescription': 'Description',
      'repositoryName': 'Repository (owner/repo)',
      'defaultBranch': 'Default Branch',
      'isPrivate': 'Private Repository',
      'projectCreatedSuccess': 'Project created successfully',
      'projectUpdatedSuccess': 'Project updated successfully',
      'projectDeletedSuccess': 'Project deleted successfully',
      'deleteProjectConfirm': 'Are you sure you want to delete this project? This will remove all associated pipelines.',
      'projectDetails': 'Project Details',
      'overviewTab': 'Overview',
      'pipelinesTab': 'Pipelines',
      'deploymentsTab': 'Deployments',
      'settingsTab': 'Project Settings',
      'noProjectsFound': 'No projects available. Create your first project!',

      // Pipelines
      'pipelineDetails': 'Pipeline Details',
      'reRunPipeline': 'Re-run Pipeline',
      'cancelPipeline': 'Cancel Run',
      'pipelineTriggered': 'Pipeline run triggered successfully',
      'branch': 'Branch',
      'commit': 'Commit',
      'triggeredBy': 'Triggered By',
      'duration': 'Duration',
      'startedAt': 'Started',
      'buildNumber': 'Build #',
      'stages': 'Pipeline Stages',
      'stageBuild': 'Build & Compile',
      'stageTest': 'Automated Tests',
      'stageSecurity': 'Security & Vulnerability Scan',
      'stageDocker': 'Container Image Build',
      'stageDeploy': 'Deployment Delivery',
      'logsConsole': 'Console Output',
      'noPipelinesFound': 'No pipelines recorded yet',

      // Deployments
      'environment': 'Environment',
      'production': 'Production',
      'staging': 'Staging',
      'preview': 'Preview',
      'deployedAt': 'Deployed At',
      'version': 'Version',
      'url': 'Target URL',
      'deploySuccess': 'Healthy',
      'deployFailed': 'Unhealthy',
      'deploying': 'Deploying',
      'rolledBack': 'Rolled Back',
      'noDeploymentsFound': 'No deployments recorded yet',
      'triggerDeployment': 'New Deployment',

      // Activity
      'activityHistory': 'Activity History',
      'allActivity': 'All Activity',
      'pipelineRuns': 'Pipeline Runs',
      'deploymentEvents': 'Deployments',
      'projectEvents': 'Projects',
      'noActivityFound': 'No activities recorded yet',

      // Notifications
      'markAllAsRead': 'Mark all as read',
      'noNotifications': 'You are all caught up!',
      'notificationMarked': 'Notifications updated',

      // Profile
      'editProfile': 'Edit Profile',
      'roleTitle': 'Senior DevOps Engineer',
      'profileStatistics': 'Overview Statistics',
      'linkedAccounts': 'Linked Accounts',
      'emailAccount': 'Email & Password',
      'googleAccount': 'Google Account',
      'accountDetails': 'Account Details',
      'memberSince': 'Member Since',

      // Settings
      'appearance': 'Appearance',
      'theme': 'Theme Mode',
      'themeDark': 'Dark Mode (GitHub/DevOps)',
      'themeLight': 'Light Mode',
      'themeSystem': 'System Default',
      'language': 'Language',
      'english': 'English',
      'french': 'Français (French)',
      'arabic': 'العربية (Arabic)',
      'notificationsSettings': 'Notification Preferences',
      'notifyOnFailures': 'Alert on Pipeline Failures',
      'notifyOnDeployments': 'Notify on Production Deployments',
      'adSupport': 'Sponsored Ad',
      'appInfo': 'Application Info',

      // About
      'architectureTitle': 'DevOpsFlow Architecture',
      'architectureDesc': 'Built with Clean Architecture, Flutter, Cloud Firestore, Firebase Authentication, Riverpod, and GoRouter.',
      'part1Notice': 'Part 1 & 2 Complete: Mobile Foundation, Firebase Integration, GitHub REST API, and Firebase Cloud Messaging.',

      // Part 2: GitHub Integration & Push Notifications
      'githubIntegration': 'GitHub Integration',
      'connectGithub': 'Connect GitHub Account',
      'githubConnected': 'GitHub Connected',
      'githubDisconnected': 'Not Connected',
      'disconnectGithub': 'Disconnect GitHub',
      'disconnectConfirm': 'Are you sure you want to disconnect your GitHub account?',
      'personalAccessToken': 'Personal Access Token',
      'patHint': 'ghp_xxxxxxxxxxxxxxxxxxxx',
      'patHelp': 'Generate a GitHub token with "repo" and "workflow" scopes.',
      'verifyAndSave': 'Verify & Save Token',
      'connectedAs': 'Connected as',
      'gitHubRepos': 'GitHub Repositories',
      'gitHubWorkflows': 'GitHub Actions Workflows',
      'workflowRuns': 'Workflow Runs',
      'triggerWorkflow': 'Run Workflow Dispatch',
      'branchToRun': 'Target Branch',
      'dispatchSuccess': 'Workflow dispatch triggered on GitHub Actions!',
      'viewOnGithub': 'View on GitHub',
      'syncPipelines': 'Sync GitHub Actions',
      'liveLogs': 'Live Console Logs',
      'noLogsAvailable': 'No log output available for this step.',
      'aiLogAssistant': 'AI Pipeline Assistant',
      'aiAnalyzeFailure': 'Analyze Failure with AI',
      'aiAnalyzing': 'Analyzing logs and determining root cause...',
      'aiRootCause': 'Detected Root Cause',
      'aiSuggestedFix': 'Actionable Fix Suggestions',
      'aiCommands': 'Recommended CLI Commands',
      'aiEducational': 'DevOps / CI/CD Concept',
      'aiSanitizedNotice': 'Sensitive tokens and secrets were scrubbed before analysis.',
      'pushNotifications': 'Push Notifications (FCM)',
      'testPushNotification': 'Send Test Push Notification',
      'notificationSent': 'Test push notification sent successfully!',
      'rateLimitRemaining': 'GitHub API Rate Limit Remaining',
    },
    'fr': {
      // General / Brand
      'appName': 'DevOpsFlow',
      'appTagline': 'Surveillance des Pipelines CI/CD & Déploiements',
      'search': 'Rechercher...',
      'cancel': 'Annuler',
      'save': 'Enregistrer',
      'delete': 'Supprimer',
      'edit': 'Modifier',
      'confirm': 'Confirmer',
      'refresh': 'Actualiser',
      'viewAll': 'Voir tout',
      'close': 'Fermer',
      'retry': 'Réessayer',
      'loading': 'Chargement...',
      'empty': 'Aucune donnée trouvée',
      'all': 'Tous',
      'status': 'Statut',
      'filter': 'Filtrer',
      'actions': 'Actions',
      'success': 'Succès',
      'failed': 'Échoué',
      'running': 'En cours',
      'pending': 'En attente',
      'cancelled': 'Annulé',
      'created': 'Créé',
      'updated': 'Mis à jour',

      // Navigation & Drawer
      'dashboard': 'Tableau de bord',
      'projects': 'Projets',
      'pipelines': 'Pipelines',
      'deployments': 'Déploiements',
      'activity': 'Activité',
      'notifications': 'Notifications',
      'profile': 'Profil',
      'settings': 'Paramètres',
      'about': 'À propos de DevOpsFlow',
      'signOut': 'Se déconnecter',
      'signOutConfirmTitle': 'Déconnexion ?',
      'signOutConfirmMsg': 'Êtes-vous sûr de vouloir vous déconnecter de DevOpsFlow ?',

      // Auth screens
      'welcomeBack': 'Bienvenue',
      'signInSubtitle': 'Surveillez vos pipelines CI/CD où que vous soyez',
      'createAccount': 'Créer un compte',
      'signUpSubtitle': 'Commencez à surveiller vos pipelines et déploiements dès aujourd’hui',
      'email': 'Adresse email',
      'password': 'Mot de passe',
      'confirmPassword': 'Confirmer le mot de passe',
      'fullName': 'Nom complet',
      'signIn': 'Se connecter',
      'signUp': 'S’inscrire',
      'signInWithGoogle': 'Continuer avec Google',
      'forgotPassword': 'Mot de passe oublié ?',
      'forgotPasswordSubtitle': 'Entrez votre email pour recevoir un lien de réinitialisation',
      'sendResetLink': 'Envoyer le lien',
      'alreadyHaveAccount': 'Vous avez déjà un compte ? Se connecter',
      'dontHaveAccount': 'Pas encore de compte ? S’inscrire',
      'resetEmailSent': 'Lien de réinitialisation envoyé à votre email',
      'fieldRequired': 'Ce champ est requis',
      'invalidEmail': 'Veuillez saisir un email valide',
      'passwordTooShort': 'Le mot de passe doit comporter au moins 6 caractères',
      'passwordsDoNotMatch': 'Les mots de passe ne correspondent pas',

      // Dashboard
      'greeting': 'Bonjour,',
      'dashboardSummary': 'Aperçu des Pipelines & Déploiements',
      'totalProjects': 'Projets',
      'totalPipelines': 'Total Pipelines',
      'successRate': 'Taux de succès',
      'failedPipelines': 'Échoués',
      'runningPipelines': 'En cours',
      'successfulPipelines': 'Réussis',
      'recentPipelines': 'Exécutions Récentes de Pipelines',
      'recentDeployments': 'Déploiements Récents',
      'activityTrend': 'Tendance d’activité (7 derniers jours)',
      'triggerPipelineQuick': 'Déclencher Pipeline',

      // Projects
      'newProject': 'Nouveau Projet',
      'createProjectTitle': 'Créer un Nouveau Projet',
      'projectName': 'Nom du Projet',
      'projectDescription': 'Description',
      'repositoryName': 'Dépôt (propriétaire/dépôt)',
      'defaultBranch': 'Branche par défaut',
      'isPrivate': 'Dépôt privé',
      'projectCreatedSuccess': 'Projet créé avec succès',
      'projectUpdatedSuccess': 'Projet mis à jour avec succès',
      'projectDeletedSuccess': 'Projet supprimé avec succès',
      'deleteProjectConfirm': 'Êtes-vous sûr de vouloir supprimer ce projet ? Tous les pipelines associés seront effacés.',
      'projectDetails': 'Détails du Projet',
      'overviewTab': 'Aperçu',
      'pipelinesTab': 'Pipelines',
      'deploymentsTab': 'Déploiements',
      'settingsTab': 'Paramètres',
      'noProjectsFound': 'Aucun projet disponible. Créez votre premier projet !',

      // Pipelines
      'pipelineDetails': 'Détails du Pipeline',
      'reRunPipeline': 'Relancer le Pipeline',
      'cancelPipeline': 'Annuler l’exécution',
      'pipelineTriggered': 'Exécution du pipeline lancée avec succès',
      'branch': 'Branche',
      'commit': 'Commit',
      'triggeredBy': 'Déclenché par',
      'duration': 'Durée',
      'startedAt': 'Démarré le',
      'buildNumber': 'Build n°',
      'stages': 'Étapes du Pipeline',
      'stageBuild': 'Compilation & Build',
      'stageTest': 'Tests Automatisés',
      'stageSecurity': 'Analyse de Vulnérabilités',
      'stageDocker': 'Construction Image Docker',
      'stageDeploy': 'Livraison Déploiement',
      'logsConsole': 'Console de sortie',
      'noPipelinesFound': 'Aucun pipeline enregistré pour l’instant',

      // Deployments
      'environment': 'Environnement',
      'production': 'Production',
      'staging': 'Staging',
      'preview': 'Preview',
      'deployedAt': 'Déployé le',
      'version': 'Version',
      'url': 'URL Cible',
      'deploySuccess': 'Opérationnel',
      'deployFailed': 'Erreur',
      'deploying': 'Déploiement en cours',
      'rolledBack': 'Restauré (Rollback)',
      'noDeploymentsFound': 'Aucun déploiement enregistré pour l’instant',
      'triggerDeployment': 'Nouveau Déploiement',

      // Activity
      'activityHistory': 'Historique d’Activité',
      'allActivity': 'Toutes les activités',
      'pipelineRuns': 'Pipelines',
      'deploymentEvents': 'Déploiements',
      'projectEvents': 'Projets',
      'noActivityFound': 'Aucune activité enregistrée',

      // Notifications
      'markAllAsRead': 'Tout marquer comme lu',
      'noNotifications': 'Vous êtes à jour !',
      'notificationMarked': 'Notifications mises à jour',

      // Profile
      'editProfile': 'Modifier le profil',
      'roleTitle': 'Ingénieur DevOps Senior',
      'profileStatistics': 'Statistiques Générales',
      'linkedAccounts': 'Comptes Associés',
      'emailAccount': 'Email & Mot de passe',
      'googleAccount': 'Compte Google',
      'accountDetails': 'Détails du compte',
      'memberSince': 'Membre depuis',

      // Settings
      'appearance': 'Apparence',
      'theme': 'Mode Thème',
      'themeDark': 'Mode Sombre (GitHub/DevOps)',
      'themeLight': 'Mode Clair',
      'themeSystem': 'Système par défaut',
      'language': 'Langue',
      'english': 'English (Anglais)',
      'french': 'Français',
      'arabic': 'العربية (Arabe)',
      'notificationsSettings': 'Préférences de Notifications',
      'notifyOnFailures': 'Alerter en cas d’échec de pipeline',
      'notifyOnDeployments': 'Notifier sur les déploiements de production',
      'adSupport': 'Annonce Sponsorisée',
      'appInfo': 'Informations sur l’application',

      // About
      'architectureTitle': 'Architecture DevOpsFlow',
      'architectureDesc': 'Développé avec Clean Architecture, Flutter, Cloud Firestore, Firebase Authentication, Riverpod et GoRouter.',
      'part1Notice': 'Parties 1 & 2 Complètes : Fondations Mobiles, Intégration Firebase, API REST GitHub et Firebase Cloud Messaging.',

      // Part 2: GitHub Integration & Push Notifications
      'githubIntegration': 'Intégration GitHub',
      'connectGithub': 'Connecter un compte GitHub',
      'githubConnected': 'GitHub Connecté',
      'githubDisconnected': 'Non Connecté',
      'disconnectGithub': 'Déconnecter GitHub',
      'disconnectConfirm': 'Êtes-vous sûr de vouloir déconnecter votre compte GitHub ?',
      'personalAccessToken': 'Jeton d’Accès Personnel (PAT)',
      'patHint': 'ghp_xxxxxxxxxxxxxxxxxxxx',
      'patHelp': 'Générez un jeton GitHub avec les permissions "repo" et "workflow".',
      'verifyAndSave': 'Vérifier & Enregistrer',
      'connectedAs': 'Connecté en tant que',
      'gitHubRepos': 'Dépôts GitHub',
      'gitHubWorkflows': 'Workflows GitHub Actions',
      'workflowRuns': 'Exécutions de Workflows',
      'triggerWorkflow': 'Déclencher Workflow Dispatch',
      'branchToRun': 'Branche cible',
      'dispatchSuccess': 'Exécution du workflow envoyée à GitHub Actions !',
      'viewOnGithub': 'Voir sur GitHub',
      'syncPipelines': 'Synchroniser GitHub Actions',
      'liveLogs': 'Console de Logs en Direct',
      'noLogsAvailable': 'Aucun log disponible pour cette étape.',
      'aiLogAssistant': 'Assistant IA Pipeline',
      'aiAnalyzeFailure': 'Analyser l’échec avec l’IA',
      'aiAnalyzing': 'Analyse des logs et détection de la cause racine...',
      'aiRootCause': 'Cause Racine Détectée',
      'aiSuggestedFix': 'Solutions Recommandées',
      'aiCommands': 'Commandes CLI Recommandées',
      'aiEducational': 'Concept DevOps / CI/CD',
      'aiSanitizedNotice': 'Les secrets et jetons ont été automatiquement masqués avant analyse.',
      'pushNotifications': 'Notifications Push (FCM)',
      'testPushNotification': 'Envoyer Notification de Test',
      'notificationSent': 'Notification de test envoyée avec succès !',
      'rateLimitRemaining': 'Limite de requêtes GitHub restante',
    },
    'ar': {
      // General / Brand
      'appName': 'DevOpsFlow',
      'appTagline': 'مراقبة خطوط الأنابيب CI/CD والعمليات النشطة',
      'search': 'بحث...',
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'delete': 'حذف',
      'edit': 'تعديل',
      'confirm': 'تأكيد',
      'refresh': 'تحديث',
      'viewAll': 'عرض الكل',
      'close': 'إغلاق',
      'retry': 'إعادة المحاولة',
      'loading': 'جاري التحميل...',
      'empty': 'لا توجد بيانات متاحة',
      'all': 'الكل',
      'status': 'الحالة',
      'filter': 'تصفية',
      'actions': 'الإجراءات',
      'success': 'ناجح',
      'failed': 'فاشل',
      'running': 'قيد التشغيل',
      'pending': 'معلق',
      'cancelled': 'ملغى',
      'created': 'تم الإنشاء',
      'updated': 'تم التحديث',

      // Navigation & Drawer
      'dashboard': 'لوحة التحكم',
      'projects': 'المشاريع',
      'pipelines': 'خطوط الأنابيب',
      'deployments': 'عمليات النشر',
      'activity': 'سجل النشاط',
      'notifications': 'الإشعارات',
      'profile': 'الملف الشخصي',
      'settings': 'الإعدادات',
      'about': 'عن DevOpsFlow',
      'signOut': 'تسجيل الخروج',
      'signOutConfirmTitle': 'تسجيل الخروج؟',
      'signOutConfirmMsg': 'هل أنت متأكد من رغبتك في تسجيل الخروج من DevOpsFlow؟',

      // Auth screens
      'welcomeBack': 'مرحباً بعودتك',
      'signInSubtitle': 'راقب خطوط أنابيب CI/CD في أي وقت ومن أي مكان',
      'createAccount': 'إنشاء حساب جديد',
      'signUpSubtitle': 'ابدأ بمراقبة مشاريعك وعمليات النشر اليوم',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'confirmPassword': 'تأكيد كلمة المرور',
      'fullName': 'الاسم الكامل',
      'signIn': 'تسجيل الدخول',
      'signUp': 'إنشاء الحساب',
      'signInWithGoogle': 'المتابعة باستخدام Google',
      'forgotPassword': 'نسيت كلمة المرور؟',
      'forgotPasswordSubtitle': 'أدخل بريدك الإلكتروني لتلقي رابط إعادة تعيين كلمة المرور',
      'sendResetLink': 'إرسال رابط إعادة التعيين',
      'alreadyHaveAccount': 'لديك حساب بالفعل؟ تسجيل الدخول',
      'dontHaveAccount': 'ليس لديك حساب؟ إنشاء حساب',
      'resetEmailSent': 'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',
      'fieldRequired': 'هذا الحقل مطلوب',
      'invalidEmail': 'يرجى إدخال بريد إلكتروني صالح',
      'passwordTooShort': 'يجب أن لا تقل كلمة المرور عن 6 أحرف',
      'passwordsDoNotMatch': 'كلمات المرور غير متطابقة',

      // Dashboard
      'greeting': 'أهلاً،',
      'dashboardSummary': 'نظرة عامة على خطوط الأنابيب والنشر',
      'totalProjects': 'المشاريع',
      'totalPipelines': 'إجمالي الأنابيب',
      'successRate': 'نسبة النجاح',
      'failedPipelines': 'فاشلة',
      'runningPipelines': 'قيد التشغيل',
      'successfulPipelines': 'ناجحة',
      'recentPipelines': 'عمليات التشغيل الأخيرة',
      'recentDeployments': 'عمليات النشر الأخيرة',
      'activityTrend': 'مخطط النشاط (آخر 7 أيام)',
      'triggerPipelineQuick': 'تشغيل خط أنابيب',

      // Projects
      'newProject': 'مشروع جديد',
      'createProjectTitle': 'إنشاء مشروع جديد',
      'projectName': 'اسم المشروع',
      'projectDescription': 'الوصف',
      'repositoryName': 'المستودع (المالك/المستودع)',
      'defaultBranch': 'الفرع الافتراضي',
      'isPrivate': 'مستودع خاص',
      'projectCreatedSuccess': 'تم إنشاء المشروع بنجاح',
      'projectUpdatedSuccess': 'تم تحديث المشروع بنجاح',
      'projectDeletedSuccess': 'تم حذف المشروع بنجاح',
      'deleteProjectConfirm': 'هل أنت متأكد من حذف هذا المشروع؟ سيتم حذف جميع خطوط الأنابيب المرتبطة به.',
      'projectDetails': 'تفاصيل المشروع',
      'overviewTab': 'نظرة عامة',
      'pipelinesTab': 'خطوط الأنابيب',
      'deploymentsTab': 'عمليات النشر',
      'settingsTab': 'إعدادات المشروع',
      'noProjectsFound': 'لا توجد مشاريع متاحة. أنشئ مشروعك الأول الآن!',

      // Pipelines
      'pipelineDetails': 'تفاصيل خط الأنابيب',
      'reRunPipeline': 'إعادة تشغيل الأنبوب',
      'cancelPipeline': 'إلغاء التشغيل',
      'pipelineTriggered': 'تم تشغيل خط الأنابيب بنجاح',
      'branch': 'الفرع',
      'commit': 'الإيداع',
      'triggeredBy': 'تم التشغيل بواسطة',
      'duration': 'المدة',
      'startedAt': 'تاريخ البدء',
      'buildNumber': 'رقم البناء #',
      'stages': 'مراحل خط الأنابيب',
      'stageBuild': 'البناء والترجمة',
      'stageTest': 'الاختبارات الآلية',
      'stageSecurity': 'الفحص الأمني والتحقق',
      'stageDocker': 'بناء صورة الحاوية',
      'stageDeploy': 'تسليم النشر',
      'logsConsole': 'مخرجات الطرفية',
      'noPipelinesFound': 'لم يتم تسجيل أي خطوط أنابيب حتى الآن',

      // Deployments
      'environment': 'البيئة',
      'production': 'الإنتاج (Production)',
      'staging': 'التجريبية (Staging)',
      'preview': 'المعاينة (Preview)',
      'deployedAt': 'تاريخ النشر',
      'version': 'الإصدار',
      'url': 'الرابط المستهدف',
      'deploySuccess': 'سليم ومستقر',
      'deployFailed': 'فشل النشر',
      'deploying': 'جاري النشر',
      'rolledBack': 'تم التراجع',
      'noDeploymentsFound': 'لا توجد عمليات نشر حتى الآن',
      'triggerDeployment': 'نشر جديد',

      // Activity
      'activityHistory': 'سجل النشاطات',
      'allActivity': 'كافة النشاطات',
      'pipelineRuns': 'خطوط الأنابيب',
      'deploymentEvents': 'عمليات النشر',
      'projectEvents': 'المشاريع',
      'noActivityFound': 'لا توجد أنشطة مسجلة حتى الآن',

      // Notifications
      'markAllAsRead': 'تحديد الكل كمقروء',
      'noNotifications': 'أنت مطلع على كافة التحديثات!',
      'notificationMarked': 'تم تحديث الإشعارات',

      // Profile
      'editProfile': 'تعديل الملف الشخصي',
      'roleTitle': 'مهندس DevOps متقدم',
      'profileStatistics': 'إحصائيات عامة',
      'linkedAccounts': 'الحسابات المرتبطة',
      'emailAccount': 'البريد وكلمة المرور',
      'googleAccount': 'حساب Google',
      'accountDetails': 'تفاصيل الحساب',
      'memberSince': 'عضو منذ',

      // Settings
      'appearance': 'المظهر',
      'theme': 'نمط السمة',
      'themeDark': 'الوضع المظلم (GitHub/DevOps)',
      'themeLight': 'الوضع المضيء',
      'themeSystem': 'سمة النظام التلقائية',
      'language': 'اللغة',
      'english': 'English (الإنجليزية)',
      'french': 'Français (الفرنسية)',
      'arabic': 'العربية',
      'notificationsSettings': 'خيارات الإشعارات',
      'notifyOnFailures': 'تنبيه عند فشل خطوط الأنابيب',
      'notifyOnDeployments': 'إشعار عند عمليات نشر الإنتاج',
      'adSupport': 'إعلان ممول',
      'appInfo': 'معلومات التطبيق',

      // About
      'architectureTitle': 'بنية DevOpsFlow',
      'architectureDesc': 'تم بناء التطبيق وفق Clean Architecture باستخدام Flutter و Cloud Firestore و Firebase Authentication و Riverpod و GoRouter.',
      'part1Notice': 'اكتمال الجزأين 1 و 2: الأساس المحمول، تكامل Firebase، واجهة برمجة تطبيقات GitHub REST وإشعارات Firebase Cloud Messaging.',

      // Part 2: GitHub Integration & Push Notifications
      'githubIntegration': 'تكامل GitHub',
      'connectGithub': 'ربط حساب GitHub',
      'githubConnected': 'متصل بـ GitHub',
      'githubDisconnected': 'غير متصل',
      'disconnectGithub': 'إلغاء ربط GitHub',
      'disconnectConfirm': 'هل أنت متأكد من رغبتك في إلغاء ربط حساب GitHub؟',
      'personalAccessToken': 'رمز الوصول الشخصي (PAT)',
      'patHint': 'ghp_xxxxxxxxxxxxxxxxxxxx',
      'patHelp': 'أنشئ رمز GitHub مع صلاحيات "repo" و "workflow".',
      'verifyAndSave': 'التحقق والحفظ',
      'connectedAs': 'متصل باسم',
      'gitHubRepos': 'مستودعات GitHub',
      'gitHubWorkflows': 'سير عمل GitHub Actions',
      'workflowRuns': 'تشغيلات سير العمل',
      'triggerWorkflow': 'تشغيل سير العمل (Dispatch)',
      'branchToRun': 'الفرع المستهدف',
      'dispatchSuccess': 'تم إرسال طلب التشغيل إلى GitHub Actions بنجاح!',
      'viewOnGithub': 'عرض في GitHub',
      'syncPipelines': 'مزامنة GitHub Actions',
      'liveLogs': 'سجلات الطرفية الحية',
      'noLogsAvailable': 'لا توجد سجلات متاحة لهذه الخطوة.',
      'aiLogAssistant': 'مساعد الذكاء الاصطناعي للأنابيب',
      'aiAnalyzeFailure': 'تحليل الفشل بالذكاء الاصطناعي',
      'aiAnalyzing': 'جاري تحليل السجلات وتحديد السبب الجذري...',
      'aiRootCause': 'السبب الجذري المكتشف',
      'aiSuggestedFix': 'الحلول المقترحة',
      'aiCommands': 'أوامر الطرفية الموصى بها',
      'aiEducational': 'مفهوم DevOps / CI/CD',
      'aiSanitizedNotice': 'تم تنقية الرموز والبيانات الحساسة تلقائياً قبل التحليل.',
      'pushNotifications': 'الإشعارات الفورية (FCM)',
      'testPushNotification': 'إرسال إشعار تجريبي',
      'notificationSent': 'تم إرسال الإشعار التجريبي بنجاح!',
      'rateLimitRemaining': 'المتبقي من حدود طلبات GitHub API',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  // Convenient typed getters
  String get appName => translate('appName');
  String get appTagline => translate('appTagline');
  String get search => translate('search');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get confirm => translate('confirm');
  String get refresh => translate('refresh');
  String get viewAll => translate('viewAll');
  String get close => translate('close');
  String get retry => translate('retry');
  String get loading => translate('loading');
  String get empty => translate('empty');
  String get all => translate('all');
  String get status => translate('status');
  String get filter => translate('filter');
  String get actions => translate('actions');
  String get success => translate('success');
  String get failed => translate('failed');
  String get running => translate('running');
  String get pending => translate('pending');
  String get cancelled => translate('cancelled');
  String get created => translate('created');
  String get updated => translate('updated');

  // Navigation
  String get dashboard => translate('dashboard');
  String get projects => translate('projects');
  String get pipelines => translate('pipelines');
  String get deployments => translate('deployments');
  String get activity => translate('activity');
  String get notifications => translate('notifications');
  String get profile => translate('profile');
  String get settings => translate('settings');
  String get about => translate('about');
  String get signOut => translate('signOut');
  String get signOutConfirmTitle => translate('signOutConfirmTitle');
  String get signOutConfirmMsg => translate('signOutConfirmMsg');

  // Auth
  String get welcomeBack => translate('welcomeBack');
  String get signInSubtitle => translate('signInSubtitle');
  String get createAccount => translate('createAccount');
  String get signUpSubtitle => translate('signUpSubtitle');
  String get email => translate('email');
  String get password => translate('password');
  String get confirmPassword => translate('confirmPassword');
  String get fullName => translate('fullName');
  String get signIn => translate('signIn');
  String get signUp => translate('signUp');
  String get signInWithGoogle => translate('signInWithGoogle');
  String get forgotPassword => translate('forgotPassword');
  String get forgotPasswordSubtitle => translate('forgotPasswordSubtitle');
  String get sendResetLink => translate('sendResetLink');
  String get alreadyHaveAccount => translate('alreadyHaveAccount');
  String get dontHaveAccount => translate('dontHaveAccount');
  String get resetEmailSent => translate('resetEmailSent');
  String get fieldRequired => translate('fieldRequired');
  String get invalidEmail => translate('invalidEmail');
  String get passwordTooShort => translate('passwordTooShort');
  String get passwordsDoNotMatch => translate('passwordsDoNotMatch');

  // Dashboard
  String get greeting => translate('greeting');
  String get dashboardSummary => translate('dashboardSummary');
  String get totalProjects => translate('totalProjects');
  String get totalPipelines => translate('totalPipelines');
  String get successRate => translate('successRate');
  String get failedPipelines => translate('failedPipelines');
  String get runningPipelines => translate('runningPipelines');
  String get successfulPipelines => translate('successfulPipelines');
  String get recentPipelines => translate('recentPipelines');
  String get recentDeployments => translate('recentDeployments');
  String get activityTrend => translate('activityTrend');
  String get triggerPipelineQuick => translate('triggerPipelineQuick');

  // Projects
  String get newProject => translate('newProject');
  String get createProjectTitle => translate('createProjectTitle');
  String get projectName => translate('projectName');
  String get projectDescription => translate('projectDescription');
  String get repositoryName => translate('repositoryName');
  String get defaultBranch => translate('defaultBranch');
  String get isPrivate => translate('isPrivate');
  String get projectCreatedSuccess => translate('projectCreatedSuccess');
  String get projectUpdatedSuccess => translate('projectUpdatedSuccess');
  String get projectDeletedSuccess => translate('projectDeletedSuccess');
  String get deleteProjectConfirm => translate('deleteProjectConfirm');
  String get projectDetails => translate('projectDetails');
  String get overviewTab => translate('overviewTab');
  String get pipelinesTab => translate('pipelinesTab');
  String get deploymentsTab => translate('deploymentsTab');
  String get settingsTab => translate('settingsTab');
  String get noProjectsFound => translate('noProjectsFound');

  // Pipelines
  String get pipelineDetails => translate('pipelineDetails');
  String get reRunPipeline => translate('reRunPipeline');
  String get cancelPipeline => translate('cancelPipeline');
  String get pipelineTriggered => translate('pipelineTriggered');
  String get branch => translate('branch');
  String get commit => translate('commit');
  String get triggeredBy => translate('triggeredBy');
  String get duration => translate('duration');
  String get startedAt => translate('startedAt');
  String get buildNumber => translate('buildNumber');
  String get stages => translate('stages');
  String get stageBuild => translate('stageBuild');
  String get stageTest => translate('stageTest');
  String get stageSecurity => translate('stageSecurity');
  String get stageDocker => translate('stageDocker');
  String get stageDeploy => translate('stageDeploy');
  String get logsConsole => translate('logsConsole');
  String get noPipelinesFound => translate('noPipelinesFound');

  // Deployments
  String get environment => translate('environment');
  String get production => translate('production');
  String get staging => translate('staging');
  String get preview => translate('preview');
  String get deployedAt => translate('deployedAt');
  String get version => translate('version');
  String get url => translate('url');
  String get deploySuccess => translate('deploySuccess');
  String get deployFailed => translate('deployFailed');
  String get deploying => translate('deploying');
  String get rolledBack => translate('rolledBack');
  String get noDeploymentsFound => translate('noDeploymentsFound');
  String get triggerDeployment => translate('triggerDeployment');

  // Activity
  String get activityHistory => translate('activityHistory');
  String get allActivity => translate('allActivity');
  String get pipelineRuns => translate('pipelineRuns');
  String get deploymentEvents => translate('deploymentEvents');
  String get projectEvents => translate('projectEvents');
  String get noActivityFound => translate('noActivityFound');

  // Notifications
  String get markAllAsRead => translate('markAllAsRead');
  String get noNotifications => translate('noNotifications');
  String get notificationMarked => translate('notificationMarked');

  // Profile
  String get editProfile => translate('editProfile');
  String get roleTitle => translate('roleTitle');
  String get profileStatistics => translate('profileStatistics');
  String get linkedAccounts => translate('linkedAccounts');
  String get emailAccount => translate('emailAccount');
  String get googleAccount => translate('googleAccount');
  String get accountDetails => translate('accountDetails');
  String get memberSince => translate('memberSince');

  // Settings
  String get appearance => translate('appearance');
  String get theme => translate('theme');
  String get themeDark => translate('themeDark');
  String get themeLight => translate('themeLight');
  String get themeSystem => translate('themeSystem');
  String get language => translate('language');
  String get english => translate('english');
  String get french => translate('french');
  String get arabic => translate('arabic');
  String get notificationsSettings => translate('notificationsSettings');
  String get notifyOnFailures => translate('notifyOnFailures');
  String get notifyOnDeployments => translate('notifyOnDeployments');
  String get adSupport => translate('adSupport');
  String get appInfo => translate('appInfo');

  // About
  String get architectureTitle => translate('architectureTitle');
  String get architectureDesc => translate('architectureDesc');
  String get part1Notice => translate('part1Notice');

  // Part 2: GitHub & Push Notifications
  String get githubIntegration => translate('githubIntegration');
  String get connectGithub => translate('connectGithub');
  String get githubConnected => translate('githubConnected');
  String get githubDisconnected => translate('githubDisconnected');
  String get disconnectGithub => translate('disconnectGithub');
  String get disconnectConfirm => translate('disconnectConfirm');
  String get personalAccessToken => translate('personalAccessToken');
  String get patHint => translate('patHint');
  String get patHelp => translate('patHelp');
  String get verifyAndSave => translate('verifyAndSave');
  String get connectedAs => translate('connectedAs');
  String get gitHubRepos => translate('gitHubRepos');
  String get gitHubWorkflows => translate('gitHubWorkflows');
  String get workflowRuns => translate('workflowRuns');
  String get triggerWorkflow => translate('triggerWorkflow');
  String get branchToRun => translate('branchToRun');
  String get dispatchSuccess => translate('dispatchSuccess');
  String get viewOnGithub => translate('viewOnGithub');
  String get syncPipelines => translate('syncPipelines');
  String get liveLogs => translate('liveLogs');
  String get noLogsAvailable => translate('noLogsAvailable');
  String get aiLogAssistant => translate('aiLogAssistant');
  String get aiAnalyzeFailure => translate('aiAnalyzeFailure');
  String get aiAnalyzing => translate('aiAnalyzing');
  String get aiRootCause => translate('aiRootCause');
  String get aiSuggestedFix => translate('aiSuggestedFix');
  String get aiCommands => translate('aiCommands');
  String get aiEducational => translate('aiEducational');
  String get aiSanitizedNotice => translate('aiSanitizedNotice');
  String get pushNotifications => translate('pushNotifications');
  String get testPushNotification => translate('testPushNotification');
  String get notificationSent => translate('notificationSent');
  String get rateLimitRemaining => translate('rateLimitRemaining');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'fr', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
