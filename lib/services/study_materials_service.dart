import '../models/study_material.dart';

class StudyMaterialsService {
  static final StudyMaterialsService instance =
      StudyMaterialsService._internal();
  factory StudyMaterialsService() => instance;
  StudyMaterialsService._internal();

  List<StudyMaterial> getAllMaterials() {
    return [
      // ══════════════════════════════════════════════════════════════
      // JAMB SYLLABUS VOLUMES (Physics, Chemistry, Biology, English, Literature)
      // ══════════════════════════════════════════════════════════════
      const StudyMaterial(
        id: 'eng_vol_1',
        title: 'Use of English: Volume I',
        subtitle: 'Comprehension, Cloze Passage & Register',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_I_Comprehension_Cloze_and_Register.pdf',
        contentPath:
            'assets/materials/content/jamb_use_of_english_volume_i_comprehension_cloze_and_register.json',
        category: MaterialCategory.volume,
        fileSize: '1.8 MB',
        tag: 'English',
        isPremiumOnly: false, // Free preview volume!
      ),
      const StudyMaterial(
        id: 'eng_vol_2',
        title: 'Use of English: Volume II',
        subtitle: 'Lexis, Antonyms & Interpretation',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_II_Lexis_and_Interpretation.pdf',
        contentPath:
            'assets/materials/content/jamb_use_of_english_volume_ii_lexis_and_interpretation.json',
        category: MaterialCategory.volume,
        fileSize: '1.4 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'eng_vol_3',
        title: 'Use of English: Volume III',
        subtitle: 'Idioms, Phrasal Verbs & Advanced Grammar',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_III_Idioms_Phrasal_Verbs_and_Grammar.pdf',
        contentPath:
            'assets/materials/content/jamb_use_of_english_volume_iii_idioms_phrasal_verbs_and_grammar.json',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'eng_vol_4',
        title: 'Use of English: Volume IV',
        subtitle: 'Sentence Structure, Concord & Reported Speech',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_IV_Structure_Concord_and_Reported_Speech.pdf',
        contentPath:
            'assets/materials/content/jamb_use_of_english_volume_iv_structure_concord_and_reported_speech.json',
        category: MaterialCategory.volume,
        fileSize: '0.7 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'eng_vol_5',
        title: 'Use of English: Volume V',
        subtitle: 'Spelling Rules, Usage & Oral English Phonology',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_V_Spelling_Usage_and_Oral_English.pdf',
        contentPath:
            'assets/materials/content/jamb_use_of_english_volume_v_spelling_usage_and_oral_english.json',
        category: MaterialCategory.volume,
        fileSize: '0.6 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'lit_guide',
        title: 'The Lekki Headmaster Complete Guide',
        subtitle:
            'Full Plot Analysis, Themes, Character Review & Past Questions',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/volumes/JAMB_The_Lekki_Headmaster_Complete_Literature_Guide.pdf',
        contentPath:
            'assets/materials/content/jamb_the_lekki_headmaster_complete_literature_guide.json',
        category: MaterialCategory.volume,
        fileSize: '0.3 MB',
        tag: 'Literature',
      ),
      const StudyMaterial(
        id: 'bio_vol_1',
        title: 'Biology: Volume I',
        subtitle: 'Cell Biology, Microorganisms & Diversity of Life',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_I_Cell_Biology_and_Diversity_of_Life.pdf',
        contentPath:
            'assets/materials/content/jamb_biology_volume_i_cell_biology_and_diversity_of_life.json',
        category: MaterialCategory.volume,
        fileSize: '0.6 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'bio_vol_2',
        title: 'Biology: Volume II',
        subtitle: 'Animal Diversity, Nutrition & Digestive Systems',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_II_Animal_Diversity_Nutrition_and_Digestion.pdf',
        contentPath:
            'assets/materials/content/jamb_biology_volume_ii_animal_diversity_nutrition_and_digestion.json',
        category: MaterialCategory.volume,
        fileSize: '0.6 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'bio_vol_3',
        title: 'Biology: Volume III',
        subtitle: 'Support, Transport, Excretion & Respiration',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_III_Support_Transport_Excretion_Respiration_and_Plant_Reproduction.pdf',
        contentPath:
            'assets/materials/content/jamb_biology_volume_iii_support_transport_excretion_respiration_and_plant_reproduction.json',
        category: MaterialCategory.volume,
        fileSize: '0.8 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'bio_vol_4',
        title: 'Biology: Volume IV',
        subtitle: 'Animal Reproduction, Coordination & Health',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_IV_Animal_Reproduction_Coordination_Agriculture_and_Health.pdf',
        contentPath:
            'assets/materials/content/jamb_biology_volume_iv_animal_reproduction_coordination_agriculture_and_health.json',
        category: MaterialCategory.volume,
        fileSize: '0.6 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'bio_vol_5',
        title: 'Biology: Volume V',
        subtitle: 'Ecology, Genetics, Heredity & Evolution',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_V_Ecology_Heredity_and_Evolution.pdf',
        contentPath:
            'assets/materials/content/jamb_biology_volume_v_ecology_heredity_and_evolution.json',
        category: MaterialCategory.volume,
        fileSize: '0.9 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'che_vol_1',
        title: 'Chemistry: Volume I',
        subtitle: 'Foundations of Chemistry, Atomic Structure & Periodicity',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_I_Foundations_of_Chemistry.pdf',
        contentPath:
            'assets/materials/content/jamb_chemistry_volume_i_foundations_of_chemistry.json',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'che_vol_2',
        title: 'Chemistry: Volume II',
        subtitle: 'Chemical Reactions, Quantitative & Physical Chemistry',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_II_Reactions_Quantitative_and_Physical_Chemistry.pdf',
        contentPath:
            'assets/materials/content/jamb_chemistry_volume_ii_reactions_quantitative_and_physical_chemistry.json',
        category: MaterialCategory.volume,
        fileSize: '1.0 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'che_vol_3',
        title: 'Chemistry: Volume III',
        subtitle: 'Inorganic Chemistry, Metals, Non-metals & Organic Chemistry',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_III_Inorganic_and_Organic_Chemistry.pdf',
        contentPath:
            'assets/materials/content/jamb_chemistry_volume_iii_inorganic_and_organic_chemistry.json',
        category: MaterialCategory.volume,
        fileSize: '1.5 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'phy_vol_1',
        title: 'Physics: Volume I',
        subtitle: 'Measurement, Kinematics, Dynamics & Mechanics',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_I_Measurement_and_Mechanics.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.7 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'phy_vol_2',
        title: 'Physics: Volume II',
        subtitle: 'Thermal Physics, Heat Transfer & Properties of Matter',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_II_Thermal_Physics_and_Matter.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.9 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'phy_vol_3',
        title: 'Physics: Volume III',
        subtitle: 'Waves, Sound, Light Reflection, Refraction & Optics',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_III_Waves_Sound_Light_and_Optics.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.6 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'phy_vol_4',
        title: 'Physics: Volume IV',
        subtitle: 'Electricity, Magnetism, Electronics & Modern Physics',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_IV_Electricity_Magnetism_and_Modern_Physics.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.6 MB',
        tag: 'Physics',
      ),

      // ══════════════════════════════════════════════════════════════
      // JAMB OFFICIAL PAST QUESTIONS & DETAILED ANSWERS
      // ══════════════════════════════════════════════════════════════
      const StudyMaterial(
        id: 'pq_eng',
        title: 'JAMB Use of English Past Questions',
        subtitle:
            'Official UTME Past Questions with Detailed Answer Explanations',
        subject: 'Use of English',
        assetPath: 'assets/materials/past_questions/use-of-english.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.9 MB',
        tag: 'English',
        isPremiumOnly: false, // Free preview for all students
      ),
      const StudyMaterial(
        id: 'pq_mat',
        title: 'JAMB Mathematics Past Questions',
        subtitle: 'Complete UTME Past Questions with Step-by-Step Working',
        subject: 'Mathematics',
        assetPath: 'assets/materials/past_questions/mathematics.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.8 MB',
        tag: 'Mathematics',
      ),
      const StudyMaterial(
        id: 'pq_bio',
        title: 'JAMB Biology Past Questions & Answers',
        subtitle: 'Complete UTME Multiple Choice Questions & Solution Keys',
        subject: 'Biology',
        assetPath: 'assets/materials/past_questions/biology.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.0 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'pq_che',
        title: 'JAMB Chemistry Past Questions',
        subtitle: 'Comprehensive Questions, Equations & Answer Explanations',
        subject: 'Chemistry',
        assetPath: 'assets/materials/past_questions/chemistry.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.9 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'pq_phy',
        title: 'JAMB Physics Past Questions & Answers',
        subtitle: 'Formula Breakdowns, Calculations & Full Solutions',
        subject: 'Physics',
        assetPath: 'assets/materials/past_questions/physics.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.2 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'pq_eco',
        title: 'JAMB Economics Past Questions & Answers',
        subtitle: 'Micro, Macro & Applied Nigerian Economics UTME Questions',
        subject: 'Economics',
        assetPath:
            'assets/materials/past_questions/JAMB-Economics-Past-Questions-and-Answers.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.7 MB',
        tag: 'Economics',
      ),
      const StudyMaterial(
        id: 'pq_gov',
        title: 'JAMB Government Past Questions & Answers',
        subtitle:
            'Political Concepts, Constitutional History & International Relations',
        subject: 'Government',
        assetPath: 'assets/materials/past_questions/government.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.4 MB',
        tag: 'Government',
      ),
      const StudyMaterial(
        id: 'pq_com',
        title: 'JAMB Commerce Past Questions & Answers',
        subtitle: 'Trade, Business Law, Banking & Commercial Activities',
        subject: 'Commerce',
        assetPath: 'assets/materials/past_questions/commerce.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.2 MB',
        tag: 'Commerce',
      ),
      const StudyMaterial(
        id: 'pq_lit',
        title: 'JAMB Literature in English Past Questions',
        subtitle: 'Drama, Poetry, Prose & Literary Terms with Full Answers',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/past_questions/Literature-In-English-JAMB-Past-Questions-and-Answers.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.6 MB',
        tag: 'Literature',
      ),
      const StudyMaterial(
        id: 'pq_isl',
        title: 'JAMB Islamic Studies Past Questions',
        subtitle: 'Tawhid, Quran, Hadith, Sirah & Islamic Jurisprudence',
        subject: 'Islamic Studies',
        assetPath: 'assets/materials/past_questions/Islamic-Studies.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.4 MB',
        tag: 'Islamic Studies',
      ),
      const StudyMaterial(
        id: 'pq_acc',
        title: 'JAMB Principles of Accounts Past Questions',
        subtitle:
            'Double Entry, Balance Sheets, Financial Statements & Solutions',
        subject: 'Principles of Accounts',
        assetPath:
            'assets/materials/past_questions/Principles-of-Accounts-JAMB-Past-Questions.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.2 MB',
        tag: 'Accounts',
      ),

      // ══════════════════════════════════════════════════════════════
      // POST-UTME SCREENING PAST QUESTIONS (Top Nigerian Universities)
      // ══════════════════════════════════════════════════════════════
      const StudyMaterial(
        id: 'putme_unilag_gen',
        title: 'UNILAG Post-UTME General Paper',
        subtitle: 'University of Lagos Screening Test Compilation & Answers',
        subject: 'General Paper',
        institution: 'University of Lagos (UNILAG)',
        assetPath:
            'assets/materials/post_utme/UNILAG General paper Updated 2019.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '1.0 MB',
        tag: 'UNILAG',
      ),
      const StudyMaterial(
        id: 'putme_unilag_pq2',
        title: 'UNILAG Post-UTME Past Questions Vol 2',
        subtitle:
            'Full Practice Questions for Arts, Sciences & Social Sciences',
        subject: 'Screening Package',
        institution: 'University of Lagos (UNILAG)',
        assetPath:
            'assets/materials/post_utme/UNILAG-Post-UTME-Past-Questions-2.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.2 MB',
        tag: 'UNILAG',
      ),
      const StudyMaterial(
        id: 'putme_ui_full',
        title: 'UI Post-UTME Screening Questions FULL',
        subtitle: 'University of Ibadan Practice Questions for All Faculties',
        subject: 'University of Ibadan',
        institution: 'University of Ibadan (UI)',
        assetPath:
            'assets/materials/post_utme/UI Post-UTME  Questions FULL.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '2.3 MB',
        tag: 'UI',
      ),
      const StudyMaterial(
        id: 'putme_unilorin_gen',
        title: 'UNILORIN Post-UTME General Paper',
        subtitle: 'University of Ilorin CBT Screening Questions & Answers',
        subject: 'General Paper',
        institution: 'University of Ilorin (UNILORIN)',
        assetPath:
            'assets/materials/post_utme/UNILORIN POST UTME GENERAL PAPER-3-1.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.4 MB',
        tag: 'UNILORIN',
      ),
      const StudyMaterial(
        id: 'putme_unilorin_eng',
        title: 'UNILORIN Post-UTME English Papers',
        subtitle: 'University of Ilorin English CBT Questions with Solutions',
        subject: 'English',
        institution: 'University of Ilorin (UNILORIN)',
        assetPath: 'assets/materials/post_utme/UNILORIN ENGLISH Papers.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.1 MB',
        tag: 'UNILORIN',
      ),
      const StudyMaterial(
        id: 'putme_oau',
        title: 'OAU Post-UTME Past Questions',
        subtitle:
            'Obafemi Awolowo University Comprehensive Screening Questions',
        subject: 'Screening Test',
        institution: 'Obafemi Awolowo University (OAU)',
        assetPath: 'assets/materials/post_utme/OAUPOST-UTMEpastquestions-1.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '1.5 MB',
        tag: 'OAU',
      ),
      const StudyMaterial(
        id: 'putme_abu_sci',
        title: 'ABU Science, Medicine & Engineering PQ',
        subtitle: 'Ahmadu Bello University Faculty Screening Examination',
        subject: 'Sciences & Engineering',
        institution: 'Ahmadu Bello University (ABU)',
        assetPath:
            'assets/materials/post_utme/ABU Past Question Science,  Medicine and Engineering.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '1.4 MB',
        tag: 'ABU',
      ),
      const StudyMaterial(
        id: 'putme_buk',
        title: 'BUK Post-UTME Past Questions & Answers',
        subtitle: 'Bayero University Kano Complete Screening Guide',
        subject: 'Screening Guide',
        institution: 'Bayero University Kano (BUK)',
        assetPath:
            'assets/materials/post_utme/BUK POST UTME PAST QUESTIONS .pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.5 MB',
        tag: 'BUK',
      ),
      const StudyMaterial(
        id: 'putme_delsu',
        title: 'DELSU Post-UTME Screening Questions',
        subtitle: 'Delta State University Social Science & General CBT Papers',
        subject: 'Social Science & General',
        institution: 'Delta State University (DELSU)',
        assetPath:
            'assets/materials/post_utme/DELSU PAST QUESTIONS AND ANSWERS FOR SOCIAL SCIENCE.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '11.0 MB',
        tag: 'DELSU',
      ),
      const StudyMaterial(
        id: 'putme_futa_phy',
        title: 'FUTA Post-UTME Physics Questions & Answers',
        subtitle: 'Federal University of Technology Akure Technical Screening',
        subject: 'Physics',
        institution: 'FUTA',
        assetPath:
            'assets/materials/post_utme/FUTA-POst-UTME-Physics-Questions.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.7 MB',
        tag: 'FUTA',
      ),
      const StudyMaterial(
        id: 'putme_uniben',
        title: 'UNIBEN Post-UTME Screening Questions',
        subtitle: 'University of Benin Screening Exam Questions & Key Points',
        subject: 'Screening Package',
        institution: 'University of Benin (UNIBEN)',
        assetPath:
            'assets/materials/post_utme/Uniben-Post-Utme-Past-Quesitons.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '1.6 MB',
        tag: 'UNIBEN',
      ),
      const StudyMaterial(
        id: 'putme_unilorin_mth',
        title: 'UNILORIN Post-UTME Mathematics Papers',
        subtitle: 'University of Ilorin Quantitative Reasoning & Maths Drills',
        subject: 'Mathematics',
        institution: 'University of Ilorin (UNILORIN)',
        assetPath: 'assets/materials/post_utme/Unilorin maths questions .pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.1 MB',
        tag: 'UNILORIN',
      ),
      const StudyMaterial(
        id: 'putme_futa_eng',
        title: 'FUTA Post-UTME English Questions & Answers',
        subtitle:
            'Federal University of Technology Akure Use of English Screening',
        subject: 'Use of English',
        institution: 'FUTA',
        assetPath:
            'assets/materials/post_utme/FUTA-Post-UTME-English-Questions.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.5 MB',
        tag: 'FUTA',
      ),
      const StudyMaterial(
        id: 'putme_uniport',
        title: 'UNIPORT Post-UTME Sure Guide',
        subtitle:
            'University of Port Harcourt Standard Practice Screening Guide',
        subject: 'Comprehensive Screening',
        institution: 'University of Port Harcourt (UNIPORT)',
        assetPath:
            'assets/materials/post_utme/UNIPORT SURE GUIDE_Compressed.pdf',
        category: MaterialCategory.postUtme,
        fileSize: '15.4 MB',
        tag: 'UNIPORT',
      ),
    ];
  }

  List<StudyMaterial> getByCategory(MaterialCategory category) {
    return getAllMaterials().where((m) => m.category == category).toList();
  }

  List<StudyMaterial> search(String query) {
    if (query.trim().isEmpty) return getAllMaterials();
    final q = query.toLowerCase().trim();
    return getAllMaterials().where((m) {
      return m.title.toLowerCase().contains(q) ||
          m.subtitle.toLowerCase().contains(q) ||
          m.subject.toLowerCase().contains(q) ||
          (m.institution?.toLowerCase().contains(q) ?? false) ||
          m.tag.toLowerCase().contains(q);
    }).toList();
  }
}
