import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity_log_model.dart';
import '../models/deployment_model.dart';
import '../models/dev_kit_model.dart';
import '../models/goal_model.dart';
import '../models/note_model.dart';
import '../models/project_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'devlife_state_v5';
  static const String _themeKey = 'devlife_dark_theme';

  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  List<TaskModel> _tasks = [];
  List<ProjectModel> _projects = [];
  List<DeploymentModel> _deployments = [];
  List<NoteModel> _notes = [];
  List<GoalModel> _goals = [];
  List<ActivityLogModel> _activityLogs = [];
  List<DevKitModel> _devKits = [];

  int _totalTasksCompleted = 12;

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  List<ProjectModel> get projects => List.unmodifiable(_projects);
  List<DeploymentModel> get deployments => List.unmodifiable(_deployments);
  List<NoteModel> get notes => List.unmodifiable(_notes);
  List<GoalModel> get goals => List.unmodifiable(_goals);
  List<ActivityLogModel> get activityLogs => List.unmodifiable(_activityLogs);
  List<DevKitModel> get devKits => List.unmodifiable(_devKits);
  int get totalTasksCompleted => _totalTasksCompleted;

  // Active filter states
  String taskFilter = 'All';
  String taskSearch = '';
  String projectFilter = 'All';
  String projectSearch = '';
  String kitFilter = 'All';
  String kitSearch = '';
  String deploymentFilter = 'All';
  String workspaceTab = 'Notes'; // 'Notes', 'Goals', 'Activity'

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  AppState() {
    _initDevKits();
    _loadFromStorage();
  }

  void _initDevKits() {
    _devKits = [
      DevKitModel(
        iconText: 'Fl',
        title: 'Flutter Starter',
        category: 'Mobile',
        command: 'flutter create --org dev.nfs my_app',
        description: 'New Flutter project with DevLife package configuration',
      ),
      DevKitModel(
        iconText: 'Re',
        title: 'React + Vite',
        category: 'Web',
        command: 'npm create vite@latest my-app -- --template react',
        description: 'Blazing fast Vite bundler with modern React 19',
      ),
      DevKitModel(
        iconText: 'Ta',
        title: 'Tauri + Rust',
        category: 'Desktop',
        command: 'npm create tauri-app@latest',
        description: 'Lightweight desktop app with Rust backend',
      ),
      DevKitModel(
        iconText: 'Py',
        title: 'FastAPI',
        category: 'Backend',
        command: 'pip install fastapi uvicorn && uvicorn main:app --reload',
        description: 'High performance async Python REST API',
      ),
      DevKitModel(
        iconText: 'No',
        title: 'Node.js API',
        category: 'Backend',
        command: 'npm init -y && npm i express cors dotenv',
        description: 'Standard Express.js REST microservice',
      ),
      DevKitModel(
        iconText: 'Ol',
        title: 'Local AI (Ollama)',
        category: 'AI & ML',
        command: 'ollama run qwen2.5:7b',
        description: 'Zero-cloud local inference with Qwen2.5',
      ),
      DevKitModel(
        iconText: 'Gt',
        title: 'Git Toolkit',
        category: 'Workflow',
        command: 'git status -sb && git log --oneline -5',
        description: 'Quick branch status & recent 5 commits',
      ),
      DevKitModel(
        iconText: 'An',
        title: 'Android CLI',
        category: 'Mobile',
        command: 'adb devices && flutter run -d android',
        description: 'List attached Android devices and launch debug build',
      ),
    ];
  }

  void _seedDefaultData() {
    _tasks = [
      TaskModel(
        id: 1,
        title: 'Verify Vercel production SSL on donate-hub-chi.vercel.app',
        when: 'Today',
        time: '10:00 AM',
        category: 'Dev',
        priority: 'High',
        isDone: false,
      ),
      TaskModel(
        id: 2,
        title: 'Test Prenova AI reset-password endpoint on Vercel backend',
        when: 'Today',
        time: '1:30 PM',
        category: 'Backend',
        priority: 'High',
        isDone: false,
      ),
      TaskModel(
        id: 3,
        title: 'Audit Smart-Share QR code generation latency in Vite build',
        when: 'Today',
        time: '4:00 PM',
        category: 'Web',
        priority: 'Medium',
        isDone: false,
      ),
      TaskModel(
        id: 4,
        title: 'Review Folio Apple Books-style PDF page curl shader',
        when: 'Tomorrow',
        time: '11:00 AM',
        category: 'Flutter',
        priority: 'Medium',
        isDone: false,
      ),
      TaskModel(
        id: 5,
        title: 'Sync Friday FastMCP tools with local Ollama Qwen2.5',
        when: 'Upcoming',
        time: '',
        category: 'AI & ML',
        priority: 'High',
        isDone: false,
      ),
      TaskModel(
        id: 6,
        title: 'Check Nifras Dark Room v2 photo gallery render metrics',
        when: 'Today',
        time: '8:30 AM',
        category: 'Design',
        priority: 'Low',
        isDone: true,
      ),
    ];

    _projects = [
      ProjectModel(
        id: 1,
        name: 'Folio',
        subtitle: 'Apple Books-inspired minimal PDF reader',
        techStack: 'Flutter · Dart · Canvas',
        status: 'Active',
        progress: 95,
        repo: 'Folio',
        description: 'Clean e-ink aesthetic, smooth page flips, bookmarks, dark and sepia modes with persistent reader state.',
      ),
      ProjectModel(
        id: 2,
        name: 'Prenova AI',
        subtitle: 'AI clinical healthcare screening & diagnostics',
        techStack: 'Python · FastAPI · Vercel',
        status: 'Active',
        progress: 85,
        repo: 'Prenova-AI',
        description: 'End-to-end clinical AI backend with authenticated reset-password workflows, model inference endpoints, and automated Vercel CI/CD pipelines.',
      ),
      ProjectModel(
        id: 3,
        name: 'FoodX',
        subtitle: 'Food ordering & live courier tracking',
        techStack: 'Flutter · Dart · Firebase',
        status: 'Active',
        progress: 75,
        repo: 'FoodX',
        description: 'Modern food ordering app featuring real-time driver tracking, restaurant menus, cart state management, and instant order dispatch.',
      ),
      ProjectModel(
        id: 4,
        name: 'FastX',
        subtitle: 'Instant grocery delivery & express courier app',
        techStack: 'Flutter · Dart · Mapbox',
        status: 'Active',
        progress: 70,
        repo: 'FastX',
        description: 'Hyperlocal 15-minute express delivery app with live GPS tracking, route optimization, and slick dark mode checkout.',
      ),
      ProjectModel(
        id: 5,
        name: 'Restaurant Management System',
        subtitle: 'Complete POS, kitchen display & table billing system',
        techStack: 'Node.js · Express · PostgreSQL · Render',
        status: 'Completed',
        progress: 100,
        repo: 'Restaurant-Management-System',
        description: 'Full-stack restaurant operations platform managing table reservations, kitchen order tickets (KOT), real-time inventory, and invoice generation.',
      ),
      ProjectModel(
        id: 6,
        name: 'F.R.I.D.A.Y',
        subtitle: 'Local zero-cloud personal AI assistant',
        techStack: 'Tauri · React · Ollama · Rust',
        status: 'Active',
        progress: 65,
        repo: 'Friday',
        description: 'Runs Qwen2.5-7B locally through Ollama. Voice pipeline with faster-whisper, Piper TTS, OpenWakeWord, and a custom FastMCP tool server.',
      ),
      ProjectModel(
        id: 7,
        name: 'CIPHERX',
        subtitle: 'Cryptographic vault & privacy toolkit',
        techStack: 'Rust · Python · Cryptography',
        status: 'Active',
        progress: 70,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'CIPHERX',
        description: 'Client-side AES-256-GCM encryption utility for secure text notes, key derivations, and payload obfuscation.',
      ),
      ProjectModel(
        id: 8,
        name: 'DonateHub',
        subtitle: 'Community blood & relief donation network',
        techStack: 'Next.js 14 · Tailwind · Vercel',
        status: 'Completed',
        progress: 100,
        repo: 'DonateHub',
        description: 'Connecting voluntary blood donors with regional emergency hospitals, featuring blood type filtering and urgent emergency alerts.',
      ),
      ProjectModel(
        id: 9,
        name: 'Smart-Share',
        subtitle: 'Dynamic QR digital business card & link hub',
        techStack: 'React · Vite · Vercel',
        status: 'Completed',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Smart-Share',
        description: 'Generate high-resolution custom branded QR codes for contact sharing, social cards, portfolio links, and real-time scan analytics.',
      ),
      ProjectModel(
        id: 10,
        name: 'Techaa Purinjikoo',
        subtitle: 'Tanglish developer education & tutorials',
        techStack: 'Next.js · Markdown · Supabase · Vercel',
        status: 'Active',
        progress: 5,
        progressConfidence: 'High for doc status',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Techaa-Purinjikoo',
        description: 'Interactive coding tutorials explained in relatable Tamil & English (Tanglish), featuring syntax highlighting and live sandboxes.',
      ),
      ProjectModel(
        id: 11,
        name: 'PureScan AI',
        subtitle: 'AI ingredient analyzer & food safety scanner',
        techStack: 'Flutter · FastAPI · Render · Vercel',
        status: 'Active',
        progress: 45,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'PureScan-AI',
        description: 'Scan food labels and nutrition facts to instantly detect harmful additives, allergens, and ultra-processed ingredients via OCR and LLMs.',
      ),
      ProjectModel(
        id: 12,
        name: 'StudyMate AI PRO',
        subtitle: 'AI study bot & intelligent curriculum assistant',
        techStack: 'FastAPI · React · Vercel',
        status: 'Active',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'StudyMate-AI',
        description: 'Interactive AI tutor that creates flashcards, synthesizes PDF textbooks into concise summaries, and administers adaptive quizzes.',
      ),
      ProjectModel(
        id: 13,
        name: 'Apex Resume Studio',
        subtitle: 'AI resume builder & ATS keyword optimizer',
        techStack: 'Next.js · Tailwind · Node.js · Vercel',
        status: 'Completed',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Apex-Resume-Studio',
        description: 'ATS-friendly resume builder with live LaTeX/PDF preview, AI bullet-point scoring, and job-description matching.',
      ),
      ProjectModel(
        id: 14,
        name: 'Cloud-Mounter',
        subtitle: 'Unified multi-cloud file explorer & drive mounter',
        techStack: 'Flutter · Dart · Rclone',
        status: 'Active',
        progress: 50,
        repo: 'Cloud-Mounter',
        description: 'Mount Google Drive, OneDrive, S3, and SFTP as local virtual directories with background sync and bandwidth throttling.',
      ),
      ProjectModel(
        id: 15,
        name: 'DSCE App',
        subtitle: 'Campus management, attendance & academic portal',
        techStack: 'Flutter · Dart · Supabase',
        status: 'Active',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'DSCE-App',
        description: 'Student mobile portal for real-time timetable tracking, exam schedules, attendance percentage alerts, and departmental notices.',
      ),
      ProjectModel(
        id: 16,
        name: 'Bank-Link',
        subtitle: 'Multi-bank balance aggregation & financial dashboard',
        techStack: 'React · Vite · Tailwind · Vercel',
        status: 'Completed',
        progress: 100,
        repo: 'Bank-Link',
        description: 'Consolidated dashboard for tracking multi-account expenses, cash flow graphs, recurring subscriptions, and budgeting.',
      ),
      ProjectModel(
        id: 17,
        name: 'Dynamic Island',
        subtitle: 'Android floating notification pill & HUD inspired by iOS',
        techStack: 'Flutter · Kotlin · WindowManager',
        status: 'Active',
        progress: 5,
        progressConfidence: 'High for doc status',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Dynamic-Island',
        description: 'Floating interactive notch UI overlay for Android showing music playback, battery charging status, timers, and notifications.',
      ),
      ProjectModel(
        id: 18,
        name: 'Smart Parking System',
        subtitle: 'Automated QR slot reservation & billing',
        techStack: 'MERN · Node.js · Express',
        status: 'Completed',
        progress: 5,
        progressConfidence: 'High for doc status',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Smart-Parking-System',
        description: 'IoT-enabled automated parking lot manager with QR ticket entry, license plate logging, and contactless digital payments.',
      ),
      ProjectModel(
        id: 19,
        name: 'Sable-7B',
        subtitle: 'Fine-tuned reasoning LLM for developer automation',
        techStack: 'PyTorch · Transformers · Unsloth · LoRA',
        status: 'Active',
        progress: 35,
        progressConfidence: 'Low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Sable-7B',
        description: 'Custom fine-tuned 7B parameter reasoning model optimized for code refactoring, Git workflows, and API specification synthesis.',
      ),
      ProjectModel(
        id: 20,
        name: 'Fine-Tune-LLM',
        subtitle: 'Reproducible pipeline for training domain LLMs',
        techStack: 'Python · HuggingFace · Axolotl',
        status: 'Active',
        progress: 35,
        progressConfidence: 'Low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Fine-Tune-LLM',
        description: 'Automated QLoRA training scripts, dataset cleaning, quantization pipelines, and GGUF export for local deployment.',
      ),
      ProjectModel(
        id: 21,
        name: 'Telegram-Drive',
        subtitle: 'Unlimited cloud storage engine powered by Telegram Bot API',
        techStack: 'Next.js · React · Node.js · Vercel',
        status: 'Completed',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Telegram-Drive',
        description: 'Chunked file streaming and client-side encryption leveraging Telegram channel storage as a distributed file repository.',
      ),
      ProjectModel(
        id: 22,
        name: 'MoodTune',
        subtitle: 'Emotion-based Tamil & indie music streamer',
        techStack: 'React · Vite · Tailwind · Vercel',
        status: 'Completed',
        progress: 50,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'MoodTune',
        description: 'Smart playlist curator that recommends Tamil indie, soundtrack, and lo-fi tracks matching your detected work focus and energy levels.',
      ),
      ProjectModel(
        id: 23,
        name: 'Lumina-Vision',
        subtitle: 'Edge vision & camera enhancement studio',
        techStack: 'Flutter · OpenCV · C++',
        status: 'Planned',
        progress: 25,
        repo: 'Lumina-Vision',
        description: 'Mobile computer vision toolbox featuring real-time document edge rectification, OCR text extraction, and neural image upscaling.',
      ),
      ProjectModel(
        id: 24,
        name: 'Vision-AI',
        subtitle: 'Visual inspection & defect classification model',
        techStack: 'Python · PyTorch · FastAPI',
        status: 'Active',
        progress: 35,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Vision-AI',
        description: 'Computer vision pipeline for manufacturing quality control and surface anomaly detection with bounding box annotations.',
      ),
      ProjectModel(
        id: 25,
        name: 'Sentinel Intelligence',
        subtitle: 'Autonomous network anomaly & threat detection engine',
        techStack: 'Python · Scapy · FastAPI · SQLite',
        status: 'Active',
        progress: 50,
        repo: 'Sentinel-Intelligence',
        description: 'Lightweight IDS sniffing packets on local interfaces to identify port scans, ARP spoofing, and abnormal outbound traffic bursts.',
      ),
      ProjectModel(
        id: 26,
        name: 'Invito',
        subtitle: 'Modern interactive event invitations & RSVP manager',
        techStack: 'Next.js · Framer Motion · Tailwind · Vercel',
        status: 'Completed',
        progress: 100,
        repo: 'Invito',
        description: 'Elegant mobile-first digital invitation cards with RSVP confirmation forms, Google Maps directions, and calendar reminders.',
      ),
      ProjectModel(
        id: 27,
        name: 'Nifras Dark Room v2',
        subtitle: 'Cinematic photography portfolio & client proofing gallery',
        techStack: 'Next.js · Tailwind · Cloudinary · Vercel',
        status: 'Completed',
        progress: 100,
        repo: 'Nifras-DarkRoom-v2',
        description: 'Ultra-minimal dark portfolio for architectural and portrait photography with high-resolution image delivery and client albums.',
      ),
      ProjectModel(
        id: 28,
        name: 'Termux Packages',
        subtitle:
            'Build scripts & custom toolchain for Android terminal environment',
        techStack: 'Bash · C/C++ · Linux · Android',
        status: 'Active',
        progress: 85,
        repo: 'termux-packages',
        description: 'Cross-compilation build scripts and package configurations enabling full POSIX tools, utilities, and developer runtimes on Termux Android.',
      ),
      ProjectModel(
        id: 29,
        name: 'PredatorRGB',
        subtitle:
            'Custom RGB keyboard backlight & fan controller for Acer Predator',
        techStack: 'C++ · Win32 API · Qt',
        status: 'Active',
        progress: 45,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'PredatorRGB',
        description: 'Native desktop hardware utility interfacing with low-level ACPI / WMI drivers to control 4-zone RGB lighting patterns and fan curves.',
      ),
      ProjectModel(
        id: 30,
        name: 'TerraMesh AI',
        subtitle:
            'Generative 3D terrain synthesis & mesh reconstruction pipeline',
        techStack: 'Python · PyTorch · Three.js · FastAPI',
        status: 'Active',
        progress: 60,
        repo: 'TerraMesh-AI',
        description: 'Deep learning model converting satellite elevation imagery into textured 3D digital elevation models and exportable OBJ/GLTF meshes.',
      ),
      ProjectModel(
        id: 31,
        name: 'Data Cleaning & Visualization',
        subtitle:
            'Automated data curation, anomaly filtering & statistical plotting',
        techStack: 'Python · Pandas · Seaborn · Matplotlib',
        status: 'Completed',
        progress: 65,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Data-Cleaning-Visualization-Project',
        description: 'Comprehensive data science toolkit handling missing values, outlier detection, distribution normalization, and publication-ready charting.',
      ),
      ProjectModel(
        id: 32,
        name: 'Predictive Modeling ML',
        subtitle: 'Supervised regression & classification benchmark pipeline',
        techStack: 'Python · Scikit-Learn · XGBoost · Joblib',
        status: 'Completed',
        progress: 65,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Predictive-Modeling-Using-Machine-Learning',
        description: 'Modular machine learning framework with automated feature scaling, cross-validation tuning, ensemble modeling, and SHAP interpretability.',
      ),
      ProjectModel(
        id: 33,
        name: 'Real-World Data Analytics',
        subtitle:
            'Multi-domain metrics & cohort analytics for Finance & Health',
        techStack: 'Python · SQL · Plotly · Jupyter',
        status: 'Completed',
        progress: 60,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Real-world-Data-Project-Finance-Health-or-Retail-',
        description: 'End-to-end data analytics study modeling revenue retention, customer churn, transactional trends, and clinical indicator correlations.',
      ),
      ProjectModel(
        id: 34,
        name: 'Exploratory Data Analysis',
        subtitle:
            'Hypothesis testing, correlation heatmaps & distribution insights',
        techStack: 'Python · SciPy · Statsmodels · Altair',
        status: 'Completed',
        progress: 65,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Exploratory-Data-Analysis-EDA-Project',
        description: 'Statistical EDA workbook featuring bivariate hypothesis verification, PCA dimensionality reduction, and automated visual summary reports.',
      ),
      ProjectModel(
        id: 35,
        name: 'Restaurant Management System (Java)',
        subtitle:
            'Enterprise desktop dining POS, inventory & table reservation GUI',
        techStack: 'Java · JavaFX · MySQL · JDBC',
        status: 'Completed',
        progress: 100,
        repo: 'Restuarant-Management-System-in-JAVA',
        description: 'Desktop JavaFX application managing real-time table orders, kitchen tickets, staff shifts, tax receipts, and transactional MySQL records.',
      ),
      ProjectModel(
        id: 36,
        name: 'Smart Courier Service',
        subtitle: 'Cross-platform parcel booking, courier tracking & delivery dispatch',
        techStack: 'Flutter · Node.js · MongoDB',
        status: 'Active',
        progress: 50,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Smart-Courier-Service',
        description: 'Mobile courier logistics app with barcode label scanning, multi-stop route dispatching, estimated arrival alerts, and digital signature proofs.',
      ),
      ProjectModel(
        id: 37,
        name: 'NFS Programmer CLI',
        subtitle:
            'Terminal toolkit & developer automation command line interface',
        techStack: 'Python · Click · Rich · Shell',
        status: 'Completed',
        progress: 70,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'NFS-Programmer-CLI',
        description: 'Extensible CLI utility for scaffolding repositories, managing SSH/GPG keys, syncing cloud backups, and measuring coding productivity.',
      ),
      ProjectModel(
        id: 38,
        name: 'Nifras DarkRoom',
        subtitle: 'Original minimalist dark photo portfolio & showcase',
        techStack: 'HTML5 · CSS3 · JavaScript',
        status: 'Completed',
        progress: 100,
        repo: 'Nifras-DarkRoom',
        description: 'Fast, lightweight photography showcase emphasizing stark typography, curated full-bleed imagery, and smooth image lightbox transitions.',
      ),
      ProjectModel(
        id: 39,
        name: 'Calyxion Studio',
        subtitle: 'Creative digital design agency & web showcase',
        techStack: 'Next.js · Tailwind · Framer Motion',
        status: 'Active',
        progress: 80,
        repo: 'Calyxion-Studio',
        description: 'High-end agency landing page and portfolio featuring fluid scroll dynamics, dynamic theme switcher, and modern bento case studies.',
      ),
      ProjectModel(
        id: 40,
        name: 'EMD-TS',
        subtitle:
            'Empirical Mode Decomposition for time series signal processing',
        techStack: 'Python · NumPy · SciPy · Signal Processing',
        status: 'Completed',
        progress: 100,
        repo: 'EMD-TS',
        description: 'Adaptive nonlinear signal analysis package decomposing non-stationary time series into intrinsic mode functions (IMFs) and instantaneous frequencies.',
      ),
      ProjectModel(
        id: 41,
        name: 'Scholor AI',
        subtitle: 'Intelligent academic research engine & paper comprehension assistant',
        techStack: 'FastAPI · React · LangChain · ChromaDB',
        status: 'Active',
        progress: 25,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Scholor-AI',
        description: 'RAG-powered academic literature analyzer extracting methodology, citation connections, formula explanations, and critical paper summaries.',
      ),
      ProjectModel(
        id: 42,
        name: 'Aditya-L1 Solar Flare Forecasting',
        subtitle: 'Nowcasting solar flares using Aditya-L1 satellite X-ray measurements',
        techStack: 'Python · TensorFlow · AstroPy · Pandas',
        status: 'Active',
        progress: 50,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Solar-flare-forecasting-nowcasting-using-Aditya-L1-X-ray-data',
        description: 'Space weather forecasting model analyzing Aditya-L1 solar payload telemetry to predict flare intensity and coronal mass ejection timelines.',
      ),
      ProjectModel(
        id: 43,
        name: 'Personal Portfolio',
        subtitle:
            'Core developer showcase, interactive terminal & project index',
        techStack: 'React · Tailwind · Three.js · Vercel',
        status: 'Completed',
        progress: 100,
        repo: 'Portfolio',
        description: 'Interactive developer portfolio featuring interactive 3D elements, downloadable resume, dynamic project filters, and contact forms.',
      ),
      ProjectModel(
        id: 44,
        name: 'Sattam AI',
        subtitle: 'AI legal intelligence & Indian law advisory assistant',
        techStack: 'Python · FastAPI · LangChain · Pinecone',
        status: 'Active',
        progress: 60,
        repo: 'Sattam-AI',
        description: 'Specialized legal assistant trained on Indian penal codes, constitutional articles, and legal precedents with bilingual Tamil/English queries.',
      ),
      ProjectModel(
        id: 45,
        name: 'AI Smart Performance Analyzer',
        subtitle: 'Student and developer productivity analytics & predictive KPI dashboard',
        techStack: 'Python · Streamlit · Scikit-Learn',
        status: 'Completed',
        progress: 45,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'AI-Smart-Perfomance-Anlayzer',
        description: 'Performance modeling tool analyzing study habits, coding metrics, test scores, and focus intervals to forecast academic and project outcomes.',
      ),
      ProjectModel(
        id: 46,
        name: 'Dream in Parallel',
        subtitle:
            'High-throughput concurrent task runner & distributed queue demo',
        techStack: 'Go · Goroutines · WebSockets',
        status: 'Completed',
        progress: 50,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Dream-in-Parallel',
        description: 'Demonstrating lock-free concurrency patterns, parallel pipeline stages, worker pools, and live streaming WebSocket progress in Go.',
      ),
      ProjectModel(
        id: 47,
        name: 'Online Examination Management',
        subtitle:
            'Web-based proctored examination, quiz bank & auto-grading system',
        techStack: 'PHP · MySQL · Bootstrap · JavaScript',
        status: 'Completed',
        progress: 100,
        repo: 'Online-Examination-Management',
        description: 'Full examination management platform with timed testing sessions, randomized question sets, instant grading, and student score transcripts.',
      ),
      ProjectModel(
        id: 48,
        name: 'NoteShare',
        subtitle: 'Collaborative markdown note sharing & peer knowledge base',
        techStack: 'MERN · React · Node.js · MongoDB',
        status: 'Completed',
        progress: 55,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'NoteShare',
        description: 'Cloud note-sharing platform with rich Markdown editing, live syntax highlighting, tag categorization, and public link sharing.',
      ),
      ProjectModel(
        id: 49,
        name: 'AI Smart Interview Coach',
        subtitle:
            'Voice-interactive mock technical interview & AI feedback coach',
        techStack: 'Next.js · WebRTC · Whisper · FastAPI',
        status: 'Active',
        progress: 65,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'AI-Smart-Interview-Coach',
        description: 'Real-time mock interview simulator with speech recognition, question generation tailored to resumes, and instant answer evaluations.',
      ),
      ProjectModel(
        id: 50,
        name: 'NFS Learning Hub',
        subtitle: 'Open educational resource catalog & curated CS roadmaps',
        techStack: 'Docusaurus · React · Markdown',
        status: 'Completed',
        progress: 100,
        repo: 'NFS-Learning-Hub',
        description: 'Documentation portal indexing programming guides, competitive coding solutions, and engineering cheat sheets.',
      ),
      ProjectModel(
        id: 51,
        name: 'NFS Photography',
        subtitle:
            'Commercial photography portfolio & visual storytelling platform',
        techStack: 'React · Tailwind · Cloudinary',
        status: 'Completed',
        progress: 65,
        progressConfidence: 'Medium-low',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'NFS-Photography',
        description: 'Editorial photography gallery showcasing landscape, automotive, and portrait visual collections with high-fidelity lazy loading.',
      ),
      ProjectModel(
        id: 52,
        name: 'NFS Programming',
        subtitle: 'Master repository of algorithms, problem solving & technical snippets',
        techStack: 'Python · C++ · Dart · JavaScript',
        status: 'Completed',
        progress: 5,
        progressConfidence: 'High for doc status',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'NFS-Programming',
        description: 'Curated monorepo of data structure implementations, LeetCode solutions, system programming benchmarks, and utility scripts.',
      ),
      ProjectModel(
        id: 53,
        name: 'Surprise Portfolio',
        subtitle: 'Playful interactive greeting, animations & Easter eggs',
        techStack: 'HTML5 Canvas · CSS3 Animations · JavaScript',
        status: 'Completed',
        progress: 100,
        repo: 'Surprise-Portfolio',
        description: 'Experimental visual web experience with confetti physics, particle explosions, responsive typography, and sound effects.',
      ),
      ProjectModel(
        id: 54,
        name: 'NFS Programming Portfolio',
        subtitle:
            'Next-gen personal developer branding & dynamic project index',
        techStack: 'Next.js · TypeScript · Tailwind · Vercel',
        status: 'Completed',
        progress: 15,
        progressConfidence: 'High for doc status',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'NFS-Programming-Portfolio',
        description: 'Production personal website featuring live deployment health pings, GitHub API stats integration, and responsive dark aesthetics.',
      ),
      ProjectModel(
        id: 55,
        name: 'Women Safety App',
        subtitle: 'Emergency SOS trigger, live location sharing & alert beacon',
        techStack: 'Flutter · Dart · Geolocator · Twilio SMS',
        status: 'Active',
        progress: 80,
        repo: 'Women-Safety-App',
        description: 'Personal safety application featuring one-tap emergency SMS broadcast, live GPS breadcrumb tracking, shake-to-alert, and siren triggers.',
      ),
      ProjectModel(
        id: 56,
        name: 'Shaha Rice Export',
        subtitle: 'Global commodity exporter catalog & B2B international inquiry portal',
        techStack: 'React · Vite · Tailwind · Vercel',
        status: 'Completed',
        progress: 75,
        progressConfidence: 'Medium',
        isVerified: false,
        lastAudited: '2026-10-17',
        repo: 'Shaha-Rice-Export',
        description: 'Corporate export showcase displaying premium rice grain specifications, international packaging options, and bulk RFQ quote forms.',
      ),
      ProjectModel(
        id: 57,
        name: 'Untoldable Lines Portfolio',
        subtitle:
            'Literary & poetic micro-journal and creative writing showcase',
        techStack: 'Astro · Tailwind · Markdown',
        status: 'Completed',
        progress: 100,
        repo: 'Untoldable-Lines-Portfolio',
        description: 'Minimalist literary publication website with warm editorial typography, reading time estimates, and themed prose collections.',
      ),
    ];

    _deployments = [
      // --- Vercel Production Deployments (29) ---
      DeploymentModel(
        id: 1,
        name: 'Fresh Meat Telegram Proxy',
        platform: 'Vercel',
        url: 'https://fresh-meat-telegram-proxy.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 2,
        name: 'Prenova AI Backend',
        platform: 'Vercel',
        url: 'https://prenova-ai-backend.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 3,
        name: 'Nifras Dark Room v2',
        platform: 'Vercel',
        url: 'https://nifras-dark-room-v2.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 4,
        name: 'Smart Courier Service',
        platform: 'Vercel',
        url: 'https://smart-courier-service-one.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 5,
        name: 'Techaa Purinjikoo',
        platform: 'Vercel',
        url: 'https://techaa-purinjikoo.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 6,
        name: 'Nifras Dark Room Portfolio',
        platform: 'Vercel',
        url: 'https://nifras-dark-room.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 7,
        name: 'Invito Event Cards',
        platform: 'Vercel',
        url: 'https://invito-eta.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 8,
        name: 'DonateHub Blood Network',
        platform: 'Vercel',
        url: 'https://donate-hub-chi.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 9,
        name: 'PureScan AI Portfolio',
        platform: 'Vercel',
        url: 'https://ai-purescan.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 10,
        name: 'PureScan AI Verification',
        platform: 'Vercel',
        url: 'https://web-tau-six-92.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 11,
        name: 'Smart-Share QR Hub',
        platform: 'Vercel',
        url: 'https://nfs-smartshare.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 12,
        name: 'BankLink Finance Hub',
        platform: 'Vercel',
        url: 'https://banklink.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 13,
        name: 'Developer Portfolio',
        platform: 'Vercel',
        url: 'https://portfolio-theta-umber-52.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 14,
        name: 'Smart Parking System',
        platform: 'Vercel',
        url: 'https://smart-parking-system-three-psi.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 15,
        name: 'AI Smart Interview Coach',
        platform: 'Vercel',
        url: 'https://ai-smart-interview-coach.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 16,
        name: 'Dream in Parallel AI',
        platform: 'Vercel',
        url: 'https://dream-in-parallel.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 17,
        name: 'StudyMate AI Study Bot',
        platform: 'Vercel',
        url: 'https://study-mate-ai-study-bot.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 18,
        name: 'Apex Resume Studio',
        platform: 'Vercel',
        url: 'https://apex-resume-studio.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 19,
        name: 'MoodTune Tamil Music',
        platform: 'Vercel',
        url: 'https://nfs-moodtune.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 20,
        name: 'NFS Photography',
        platform: 'Vercel',
        url: 'https://nfsphotography.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 21,
        name: 'NFS Programming Static',
        platform: 'Vercel',
        url: 'https://nfs-programming-static.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 22,
        name: 'Shaha Rice Export',
        platform: 'Vercel',
        url: 'https://shaha-rice-exports.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 23,
        name: 'Sentinel Intelligence',
        platform: 'Vercel',
        url: 'https://sentinel-intelligence.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 24,
        name: 'Surprise Portfolio',
        platform: 'Vercel',
        url: 'https://surprise-portfolio.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 25,
        name: 'NFS Learning Hub',
        platform: 'Vercel',
        url: 'https://nfs-learning-hub.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 26,
        name: 'Telegram Drive Storage',
        platform: 'Vercel',
        url: 'https://nfs-telegram-drive.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 27,
        name: 'Online Examination Management',
        platform: 'Vercel',
        url: 'https://online-examination-management.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 28,
        name: 'NFS Programming',
        platform: 'Vercel',
        url: 'https://nfs-programming.vercel.app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 29,
        name: 'Untoldable Lines Poetry',
        platform: 'Vercel',
        url: 'https://untoldablelines.vercel.app',
        status: 'Live',
      ),

      // --- Render Web Services & Backends (12) ---
      DeploymentModel(
        id: 30,
        name: 'AI Smart Interview Coach',
        platform: 'Render',
        url: 'https://ai-smart-interview-coach.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 31,
        name: 'AI Smart Performance Analyzer',
        platform: 'Render',
        url: 'https://ai-smart-perfomance-anlayzer.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 32,
        name: 'Apex Resume Studio',
        platform: 'Render',
        url: 'https://apex-resume-studio.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 33,
        name: 'DSCE App',
        platform: 'Render',
        url: 'https://dsce-app.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 34,
        name: 'Lumina Vision',
        platform: 'Render',
        url: 'https://lumina-vision.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 35,
        name: 'MoodTune',
        platform: 'Render',
        url: 'https://moodtune.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 36,
        name: 'NoteShare',
        platform: 'Render',
        url: 'https://noteshare.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 37,
        name: 'PureScan AI',
        platform: 'Render',
        url: 'https://purescan-ai.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 38,
        name: 'Sattam AI',
        platform: 'Render',
        url: 'https://sattam-ai.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 39,
        name: 'StudyMate AI',
        platform: 'Render',
        url: 'https://studymate-ai.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 40,
        name: 'Techaa Purinjikoo',
        platform: 'Render',
        url: 'https://techaa-purinjikoo.onrender.com',
        status: 'Live',
      ),
      DeploymentModel(
        id: 41,
        name: 'Vision AI',
        platform: 'Render',
        url: 'https://vision-ai.onrender.com',
        status: 'Live',
      ),

      // --- Supabase Cloud Projects (4) ---
      DeploymentModel(
        id: 42,
        name: 'Techaa Purinjikoo DB',
        platform: 'Supabase',
        url: 'https://ztjzwplikwhdnwmvrnej.supabase.co',
        status: 'Live',
      ),
      DeploymentModel(
        id: 43,
        name: 'DSCE App DB',
        platform: 'Supabase',
        url: 'https://qxlyhgkbsugjsdiaggeb.supabase.co',
        status: 'Live',
      ),
      DeploymentModel(
        id: 44,
        name: 'PureScan AI',
        platform: 'Supabase',
        url: 'https://supabase.com/dashboard/project/PureScan-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 45,
        name: 'Sattam AI',
        platform: 'Supabase',
        url: 'https://supabase.com/dashboard/project/Sattam-AI',
        status: 'Live',
      ),

      // --- GitHub Production Repositories (57) ---
      DeploymentModel(
        id: 46,
        name: 'Folio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Folio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 47,
        name: 'FoodX',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/FoodX',
        status: 'Live',
      ),
      DeploymentModel(
        id: 48,
        name: 'FastX',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/FastX',
        status: 'Live',
      ),
      DeploymentModel(
        id: 49,
        name: 'Prenova-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Prenova-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 50,
        name: 'Restaurant-Management-System',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Restaurant-Management-System',
        status: 'Live',
      ),
      DeploymentModel(
        id: 51,
        name: 'CIPHERX',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/CIPHERX',
        status: 'Live',
      ),
      DeploymentModel(
        id: 52,
        name: 'Nifras-DarkRoom-v2',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Nifras-DarkRoom-v2',
        status: 'Live',
      ),
      DeploymentModel(
        id: 53,
        name: 'termux-packages',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/termux-packages',
        status: 'Live',
      ),
      DeploymentModel(
        id: 54,
        name: 'Friday',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Friday',
        status: 'Live',
      ),
      DeploymentModel(
        id: 55,
        name: 'Fine-Tune-LLM',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Fine-Tune-LLM',
        status: 'Live',
      ),
      DeploymentModel(
        id: 56,
        name: 'Sable-7B',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Sable-7B',
        status: 'Live',
      ),
      DeploymentModel(
        id: 57,
        name: 'PredatorRGB',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/PredatorRGB',
        status: 'Live',
      ),
      DeploymentModel(
        id: 58,
        name: 'TerraMesh-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/TerraMesh-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 59,
        name: 'Data-Cleaning-Visualization-Project',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Data-Cleaning-Visualization-Project',
        status: 'Live',
      ),
      DeploymentModel(
        id: 60,
        name: 'Predictive-Modeling-Using-Machine-Learning',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Predictive-Modeling-Using-Machine-Learning',
        status: 'Live',
      ),
      DeploymentModel(
        id: 61,
        name: 'Real-world-Data-Project-Finance-Health-or-Retail-',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Real-world-Data-Project-Finance-Health-or-Retail-',
        status: 'Live',
      ),
      DeploymentModel(
        id: 62,
        name: 'Exploratory-Data-Analysis-EDA-Project',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Exploratory-Data-Analysis-EDA-Project',
        status: 'Live',
      ),
      DeploymentModel(
        id: 63,
        name: 'Restuarant-Management-System-in-JAVA',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Restuarant-Management-System-in-JAVA',
        status: 'Live',
      ),
      DeploymentModel(
        id: 64,
        name: 'Cloud-Mounter',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Cloud-Mounter',
        status: 'Live',
      ),
      DeploymentModel(
        id: 65,
        name: 'DSCE-App',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/DSCE-App',
        status: 'Live',
      ),
      DeploymentModel(
        id: 66,
        name: 'Smart-Courier-Service',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Smart-Courier-Service',
        status: 'Live',
      ),
      DeploymentModel(
        id: 67,
        name: 'NFS-Programmer-CLI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NFS-Programmer-CLI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 68,
        name: 'Nifras-DarkRoom',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Nifras-DarkRoom',
        status: 'Live',
      ),
      DeploymentModel(
        id: 69,
        name: 'Invito',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Invito',
        status: 'Live',
      ),
      DeploymentModel(
        id: 70,
        name: 'DonateHub',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/DonateHub',
        status: 'Live',
      ),
      DeploymentModel(
        id: 71,
        name: 'PureScan-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/PureScan-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 72,
        name: 'Smart-Share',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Smart-Share',
        status: 'Live',
      ),
      DeploymentModel(
        id: 73,
        name: 'Bank-Link',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Bank-Link',
        status: 'Live',
      ),
      DeploymentModel(
        id: 74,
        name: 'Dynamic-Island',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Dynamic-Island',
        status: 'Live',
      ),
      DeploymentModel(
        id: 75,
        name: 'Calyxion-Studio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Calyxion-Studio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 76,
        name: 'Techaa-Purinjikoo',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Techaa-Purinjikoo',
        status: 'Live',
      ),
      DeploymentModel(
        id: 77,
        name: 'EMD-TS',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/EMD-TS',
        status: 'Live',
      ),
      DeploymentModel(
        id: 78,
        name: 'Scholor-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Scholor-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 79,
        name: 'Solar-flare-forecasting-nowcasting-using-Aditya-L1-X-ray-data',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Solar-flare-forecasting-nowcasting-using-Aditya-L1-X-ray-data',
        status: 'Live',
      ),
      DeploymentModel(
        id: 80,
        name: 'Portfolio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Portfolio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 81,
        name: 'Sattam-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Sattam-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 82,
        name: 'StudyMate-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/StudyMate-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 83,
        name: 'Apex-Resume-Studio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Apex-Resume-Studio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 84,
        name: 'Vision-AI',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Vision-AI',
        status: 'Live',
      ),
      DeploymentModel(
        id: 85,
        name: 'AI-Smart-Perfomance-Anlayzer',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/AI-Smart-Perfomance-Anlayzer',
        status: 'Live',
      ),
      DeploymentModel(
        id: 86,
        name: 'MoodTune',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/MoodTune',
        status: 'Live',
      ),
      DeploymentModel(
        id: 87,
        name: 'Lumina-Vision',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Lumina-Vision',
        status: 'Live',
      ),
      DeploymentModel(
        id: 88,
        name: 'Dream-in-Parallel',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Dream-in-Parallel',
        status: 'Live',
      ),
      DeploymentModel(
        id: 89,
        name: 'Telegram-Drive',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Telegram-Drive',
        status: 'Live',
      ),
      DeploymentModel(
        id: 90,
        name: 'Online-Examination-Management',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Online-Examination-Management',
        status: 'Live',
      ),
      DeploymentModel(
        id: 91,
        name: 'Smart-Parking-System',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Smart-Parking-System',
        status: 'Live',
      ),
      DeploymentModel(
        id: 92,
        name: 'NoteShare',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NoteShare',
        status: 'Live',
      ),
      DeploymentModel(
        id: 93,
        name: 'AI-Smart-Interview-Coach',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/AI-Smart-Interview-Coach',
        status: 'Live',
      ),
      DeploymentModel(
        id: 94,
        name: 'NFS-Learning-Hub',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NFS-Learning-Hub',
        status: 'Live',
      ),
      DeploymentModel(
        id: 95,
        name: 'NFS-Photography',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NFS-Photography',
        status: 'Live',
      ),
      DeploymentModel(
        id: 96,
        name: 'Sentinel-Intelligence',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Sentinel-Intelligence',
        status: 'Live',
      ),
      DeploymentModel(
        id: 97,
        name: 'NFS-Programming',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NFS-Programming',
        status: 'Live',
      ),
      DeploymentModel(
        id: 98,
        name: 'Surprise-Portfolio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Surprise-Portfolio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 99,
        name: 'NFS-Programming-Portfolio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/NFS-Programming-Portfolio',
        status: 'Live',
      ),
      DeploymentModel(
        id: 100,
        name: 'Women-Safety-App',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Women-Safety-App',
        status: 'Live',
      ),
      DeploymentModel(
        id: 101,
        name: 'Shaha-Rice-Export',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Shaha-Rice-Export',
        status: 'Live',
      ),
      DeploymentModel(
        id: 102,
        name: 'Untoldable-Lines-Portfolio',
        platform: 'GitHub',
        url: 'https://github.com/nfsprogramming/Untoldable-Lines-Portfolio',
        status: 'Live',
      ),
      // --- GCP Console Projects (15) ---
      DeploymentModel(
        id: 103,
        name: 'delta-ruler-k457f',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=delta-ruler-k457f',
        status: 'Live',
      ),
      DeploymentModel(
        id: 104,
        name: 'BankLink',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=banklink-5df7e',
        status: 'Live',
      ),
      DeploymentModel(
        id: 105,
        name: 'Calyxion Studio AI',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=calyxion-studio-ai-app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 106,
        name: 'DSCE App',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=balmy-curve-505613-i7',
        status: 'Live',
      ),
      DeploymentModel(
        id: 107,
        name: 'DevLife',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=devlife-c3a4f',
        status: 'Live',
      ),
      DeploymentModel(
        id: 108,
        name: 'DisasterX Emergency System',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=disasterx-system-0415',
        status: 'Live',
      ),
      DeploymentModel(
        id: 109,
        name: 'FastX',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=fastx-f5c89',
        status: 'Live',
      ),
      DeploymentModel(
        id: 110,
        name: 'FoodX',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=foodx-83022',
        status: 'Live',
      ),
      DeploymentModel(
        id: 111,
        name: 'Fresh Meat',
        platform: 'GCP',
        url:
            'https://console.cloud.google.com/welcome?project=fresh-meat-39fbb',
        status: 'Live',
      ),
      DeploymentModel(
        id: 112,
        name: 'NFS Learning Hub',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=nfs-learning-hub-2c5a7',
        status: 'Live',
      ),
      DeploymentModel(
        id: 113,
        name: 'Smart Share',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=link-to-qr-app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 114,
        name: 'StudyMate AI',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=studymate-ai-pro-app',
        status: 'Live',
      ),
      DeploymentModel(
        id: 115,
        name: 'Techaa Purinjikoo',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=techaa-purinjikoo',
        status: 'Live',
      ),
      DeploymentModel(
        id: 116,
        name: 'TerraMesh AI',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=terramesh-ai',
        status: 'Live',
      ),
      DeploymentModel(
        id: 117,
        name: 'Women Safety App',
        platform: 'GCP',
        url: 'https://console.cloud.google.com/welcome?project=women-safety-app-500719',
        status: 'Live',
      ),
      DeploymentModel(
        id: 118,
        name: 'StudyMate AI',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/studymate-ai-pro-app/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 119,
        name: 'DevLife',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/devlife-c3a4f/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 120,
        name: 'Fresh Meat',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/fresh-meat-39fbb/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 121,
        name: 'FoodX',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/foodx-83022/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 122,
        name: 'FastX',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/fastx-f5c89/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 123,
        name: 'TerraMesh AI',
        platform: 'Firebase',
        url:
            'https://console.firebase.google.com/project/terramesh-ai/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 124,
        name: 'Smart Courier Service',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/smart-courier-service/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 125,
        name: 'Smart Share',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/link-to-qr-app/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 126,
        name: 'BankLink',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/banklink-5df7e/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 127,
        name: 'Techaa Purinjikoo',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/techaa-purinjikoo/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 128,
        name: 'Calyxion Studio AI',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/calyxion-studio-ai-app/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 129,
        name: 'PureScan AI',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/purescan-ai-app/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 130,
        name: 'Scholor',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/scholor-f6ce9/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 131,
        name: 'Noteshare',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/notes-share-179cb/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 132,
        name: 'Online Examination System',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/online-examination-syste-23bf1/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 133,
        name: 'Smart Parking Service',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/smart-parking-service-c4e42/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 134,
        name: 'DisasterX Emergency System',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/disasterx-system-0415/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 135,
        name: 'NFS Learning Hub',
        platform: 'Firebase',
        url: 'https://console.firebase.google.com/project/nfs-learning-hub-2c5a7/overview',
        status: 'Live',
      ),
      DeploymentModel(
        id: 136,
        name: 'Surprise Answers',
        platform: 'Formspree',
        url: 'https://formspree.io/f/mvzbnqza',
        status: 'Live',
      ),
      DeploymentModel(
        id: 137,
        name: 'Learning Roadmap for FRIDAY',
        platform: 'Notion',
        url: 'https://app.notion.com/p/fa487b656f2943b2819f81c40f5379ed',
        status: 'Live',
      ),
      DeploymentModel(
        id: 138,
        name: 'Wedding Invitation Prompts',
        platform: 'Notion',
        url: 'https://app.notion.com/p/fa487b656f2943b2819f81c40f5379ed',
        status: 'Live',
      ),
      DeploymentModel(
        id: 139,
        name: 'The AntiGravity Build Framework',
        platform: 'Notion',
        url: 'https://app.notion.com/p/fa487b656f2943b2819f81c40f5379ed',
        status: 'Live',
      ),
      DeploymentModel(
        id: 140,
        name: 'Animated Portfolio Website (Step by Step Guide)',
        platform: 'Notion',
        url: 'https://app.notion.com/p/fa487b656f2943b2819f81c40f5379ed',
        status: 'Live',
      ),
      DeploymentModel(
        id: 141,
        name: 'Scroll-Animated Portfolio Website (Step-by-Step overview)',
        platform: 'Notion',
        url: 'https://app.notion.com/p/fa487b656f2943b2819f81c40f5379ed',
        status: 'Live',
      ),
    ];

    _notes = [
      NoteModel(
        id: 1,
        title: 'Vercel Production Domain Checklist',
        body: 'Verified DNS records for donate-hub-chi.vercel.app and nfs-smartshare.vercel.app. Auto SSL renewed.',
        tag: 'Dev',
        date: 'Today',
      ),
      NoteModel(
        id: 2,
        title: 'Prenova AI Auth Pipeline',
        body: 'Reset-password endpoint styling synced with Flutter violet palette; verify token expiry middleware.',
        tag: 'Backend',
        date: 'Yesterday',
      ),
      NoteModel(
        id: 3,
        title: 'Folio Flutter Shaders',
        body: 'Experiment with custom fragment shaders in Flutter 3.13+ for Apple Books page turning effect.',
        tag: 'Flutter',
        date: 'Mon',
      ),
    ];

    _goals = [
      GoalModel(name: 'Scale Prenova AI Backend on Vercel', progress: 85),
      GoalModel(name: 'Ship Folio PDF Reader MVP on GitHub', progress: 45),
      GoalModel(
        name: 'Enhance Friday Voice Assistant with Ollama',
        progress: 65,
      ),
    ];

    _activityLogs = [
      ActivityLogModel(
        message: 'Deployed prenova-ai-backend to production on Vercel',
        timestamp: DateTime.now().millisecondsSinceEpoch - 3600000,
      ),
      ActivityLogModel(
        message: 'Verified live deployment for DonateHub (donate-hub-chi.vercel.app)',
        timestamp: DateTime.now().millisecondsSinceEpoch - 14400000,
      ),
      ActivityLogModel(
        message: 'Updated Smart-Share QR business card on Vercel',
        timestamp: DateTime.now().millisecondsSinceEpoch - 86400000,
      ),
      ActivityLogModel(
        message: 'Pushed updates to Folio repository on GitHub',
        timestamp: DateTime.now().millisecondsSinceEpoch - 172800000,
      ),
    ];
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool(_themeKey) ?? false;

      final dataString = prefs.getString(_storageKey);
      if (dataString != null && dataString.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(dataString);
        if (data['tasks'] != null) {
          _tasks = (data['tasks'] as List)
              .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['projects'] != null) {
          _projects = (data['projects'] as List)
              .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['deployments'] != null) {
          _deployments = (data['deployments'] as List)
              .map((e) => DeploymentModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['notes'] != null) {
          _notes = (data['notes'] as List)
              .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['goals'] != null) {
          _goals = (data['goals'] as List)
              .map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['activityLogs'] != null) {
          _activityLogs = (data['activityLogs'] as List)
              .map((e) => ActivityLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        _totalTasksCompleted = data['totalTasksCompleted'] as int? ?? 12;
      } else {
        _seedDefaultData();
        _saveToStorage();
      }

      // Check persisted Google user session
      _currentUser = await _authService.getSavedUser();
    } catch (e) {
      debugPrint('Error loading state: $e');
      _seedDefaultData();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'tasks': _tasks.map((e) => e.toJson()).toList(),
        'projects': _projects.map((e) => e.toJson()).toList(),
        'deployments': _deployments.map((e) => e.toJson()).toList(),
        'notes': _notes.map((e) => e.toJson()).toList(),
        'goals': _goals.map((e) => e.toJson()).toList(),
        'activityLogs': _activityLogs.map((e) => e.toJson()).toList(),
        'totalTasksCompleted': _totalTasksCompleted,
      };
      await prefs.setString(_storageKey, jsonEncode(data));
      await prefs.setBool(_themeKey, _isDarkMode);
    } catch (e) {
      debugPrint('Error saving state: $e');
    }
  }

  // --- Authentication Methods ---
  Future<bool> loginWithRealGoogle() async {
    try {
      final user = await _authService.signInWithRealGoogle();
      if (user != null) {
        _currentUser = user;
        logActivity('Signed in with Google (${user.email})');
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Real Google login failed: $e');
      rethrow;
    }
  }

  Future<bool> loginWithSimulatedGoogle({
    String name = 'NFS Programming',
    String email = 'mohammed.nifras.000555@gmail.com',
    Duration delay = const Duration(milliseconds: 650),
  }) async {
    final user = await _authService.signInWithSimulatedGoogle(
      name: name,
      email: email,
      delay: delay,
    );
    _currentUser = user;
    logActivity('Signed in with Google ($email)');
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final email = _currentUser?.email ?? 'User';
    await _authService.signOut();
    _currentUser = null;
    logActivity('Signed out from Google ($email)');
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    HapticFeedback.lightImpact();
    notifyListeners();
    _saveToStorage();
  }

  void logActivity(String message) {
    _activityLogs.insert(
      0,
      ActivityLogModel(
        message: message,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (_activityLogs.length > 25) {
      _activityLogs = _activityLogs.sublist(0, 25);
    }
  }

  // --- Task Methods ---
  void toggleTask(int id) {
    HapticFeedback.mediumImpact();
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      task.isDone = !task.isDone;
      if (task.isDone) {
        _totalTasksCompleted++;
        logActivity('Completed: ${task.title}');
      } else {
        _totalTasksCompleted = (_totalTasksCompleted - 1).clamp(0, 9999);
      }
      notifyListeners();
      _saveToStorage();
    }
  }

  void addTask({
    required String title,
    String when = 'Today',
    String time = '',
    String category = 'Dev',
    String priority = 'Medium',
  }) {
    HapticFeedback.lightImpact();
    final newTask = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title.trim(),
      when: when,
      time: time,
      category: category,
      priority: priority,
      isDone: false,
    );
    _tasks.insert(0, newTask);
    logActivity('Added task: ${newTask.title}');
    notifyListeners();
    _saveToStorage();
  }

  void deleteTask(int id) {
    HapticFeedback.lightImpact();
    final task = _tasks.firstWhere(
      (t) => t.id == id,
      orElse: () => _tasks.first,
    );
    _tasks.removeWhere((t) => t.id == id);
    logActivity('Deleted task: ${task.title}');
    notifyListeners();
    _saveToStorage();
  }

  void restoreTask(TaskModel task) {
    _tasks.insert(0, task);
    notifyListeners();
    _saveToStorage();
  }

  // --- Project Methods ---
  void addProject({
    required String name,
    required String subtitle,
    required String techStack,
    required String status,
    int progress = 0,
    String repo = '',
    String description = '',
  }) {
    HapticFeedback.lightImpact();
    final newProject = ProjectModel(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name.trim(),
      subtitle: subtitle.trim(),
      techStack: techStack.trim(),
      status: status,
      progress: progress,
      repo: repo.trim(),
      description: description.trim(),
    );
    _projects.insert(0, newProject);
    logActivity('Started project: ${newProject.name}');
    notifyListeners();
    _saveToStorage();
  }

  void updateProject(ProjectModel updated) {
    HapticFeedback.lightImpact();
    final index = _projects.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _projects[index] = updated.copyWith(
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      logActivity('Updated ${updated.name} to ${updated.progress}%');
      notifyListeners();
      _saveToStorage();
    }
  }

  void deleteProject(int id) {
    HapticFeedback.lightImpact();
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
    _saveToStorage();
  }

  // --- Deployment Methods ---
  void addDeployment({
    required String name,
    required String platform,
    required String url,
    String status = 'Not set',
  }) {
    HapticFeedback.lightImpact();
    final newDep = DeploymentModel(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name.trim(),
      platform: platform,
      url: url.trim(),
      status: status,
    );
    _deployments.insert(0, newDep);
    logActivity('Added deployment: ${newDep.name}');
    notifyListeners();
    _saveToStorage();
  }

  void updateDeployment(DeploymentModel updated) {
    HapticFeedback.lightImpact();
    final index = _deployments.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _deployments[index] = updated;
      notifyListeners();
      _saveToStorage();
    }
  }

  void cycleDeploymentStatus(int id) {
    HapticFeedback.lightImpact();
    final index = _deployments.indexWhere((d) => d.id == id);
    if (index != -1) {
      _deployments[index].cycleStatus();
      logActivity(
        'Deployment ${_deployments[index].name} set to ${_deployments[index].status}',
      );
      notifyListeners();
      _saveToStorage();
    }
  }

  void deleteDeployment(int id) {
    HapticFeedback.lightImpact();
    _deployments.removeWhere((d) => d.id == id);
    notifyListeners();
    _saveToStorage();
  }

  // --- Notes Methods ---
  void addNote({
    required String title,
    required String body,
    String tag = 'Note',
  }) {
    HapticFeedback.lightImpact();
    final newNote = NoteModel(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title.trim(),
      body: body.trim(),
      tag: tag,
      date: 'Today',
    );
    _notes.insert(0, newNote);
    logActivity('Saved note: ${newNote.title}');
    notifyListeners();
    _saveToStorage();
  }

  void deleteNote(int id) {
    HapticFeedback.lightImpact();
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
    _saveToStorage();
  }

  // --- Goals Methods ---
  void addGoal(String name) {
    HapticFeedback.lightImpact();
    _goals.add(GoalModel(name: name.trim(), progress: 0));
    logActivity('Added goal: $name');
    notifyListeners();
    _saveToStorage();
  }

  void stepGoal(int index) {
    HapticFeedback.mediumImpact();
    if (index >= 0 && index < _goals.length) {
      final goal = _goals[index];
      goal.stepProgress(10);
      if (goal.isCompleted) {
        logActivity('Goal reached: ${goal.name}');
      }
      notifyListeners();
      _saveToStorage();
    }
  }

  void deleteGoal(int index) {
    HapticFeedback.lightImpact();
    if (index >= 0 && index < _goals.length) {
      _goals.removeAt(index);
      notifyListeners();
      _saveToStorage();
    }
  }

  // --- Computed Stats ---
  List<TaskModel> get todayTasks =>
      _tasks.where((t) => t.when == 'Today').toList();

  int get todayCompletedCount => todayTasks.where((t) => t.isDone).length;

  double get todayCompletionRatio =>
      todayTasks.isEmpty ? 0.0 : (todayCompletedCount / todayTasks.length);

  List<ProjectModel> get activeProjects =>
      _projects.where((p) => p.status == 'Active').toList();

  int get upcomingTasksCount =>
      _tasks.where((t) => t.when != 'Today' && !t.isDone).length;

  List<TaskModel> get filteredTasks {
    final query = taskSearch.toLowerCase().trim();
    return _tasks.where((t) {
      final matchesFilter = switch (taskFilter) {
        'Today' => t.when == 'Today',
        'Upcoming' => t.when != 'Today' && !t.isDone,
        'Completed' => t.isDone,
        _ => true,
      };
      final matchesSearch =
          query.isEmpty || t.title.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  List<ProjectModel> get filteredProjects {
    final query = projectSearch.toLowerCase().trim();
    return _projects.where((p) {
      final matchesFilter = switch (projectFilter) {
        'Active' => p.status == 'Active',
        'Planned' => p.status == 'Planned',
        'Completed' => p.status == 'Completed',
        _ => true,
      };
      final matchesSearch =
          query.isEmpty ||
          (p.name + p.subtitle + p.techStack).toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  List<DevKitModel> get filteredKits {
    final query = kitSearch.toLowerCase().trim();
    return _devKits.where((k) {
      final matchesCategory = kitFilter == 'All' || k.category == kitFilter;
      final matchesSearch =
          query.isEmpty ||
          (k.title + k.description + k.command + k.category)
              .toLowerCase()
              .contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void setKitFilter(String filter) {
    kitFilter = filter;
    notifyListeners();
  }

  void setKitSearch(String query) {
    kitSearch = query;
    notifyListeners();
  }

  List<DeploymentModel> get filteredDeployments {
    if (deploymentFilter == 'All') return _deployments;
    return _deployments.where((d) => d.platform == deploymentFilter).toList();
  }
}
