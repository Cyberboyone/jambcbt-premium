import '../models/study_material.dart';

class StudyMaterialsService {
  static final StudyMaterialsService instance =
      StudyMaterialsService._internal();
  factory StudyMaterialsService() => instance;
  StudyMaterialsService._internal();

  /// The bundled material catalog.
  ///
  /// 37 course-style study-note volumes (14 subjects), 13 past-question
  /// papers (10 subjects) and the Post-UTME papers. To add a material:
  /// drop the PDF into `assets/materials/<folder>/`, declare the folder in
  /// `pubspec.yaml`, and add an entry here.
  List<StudyMaterial> getAllMaterials() {
    return [
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
      // JAMB COURSE-STYLE STUDY NOTES (37 volumes, 14 subjects)
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
      // Ã¢â€â‚¬Ã¢â€â‚¬ Agricultural Science Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'agricultural_science_vol_1',
        title: 'Agricultural Science: Volume 1',
        subtitle: 'The Soil and the Crop',
        subject: 'Agricultural Science',
        assetPath:
            'assets/materials/volumes/JAMB_Agricultural_Science_Volume_1_The_Soil_and_the_Crop.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Agriculture',
      ),
      const StudyMaterial(
        id: 'agricultural_science_vol_2',
        title: 'Agricultural Science: Volume 2',
        subtitle: 'The Animal and the Farm Business',
        subject: 'Agricultural Science',
        assetPath:
            'assets/materials/volumes/JAMB_Agricultural_Science_Volume_2_The_Animal_and_the_Farm_Business.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Agriculture',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Biology Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'biology_vol_1',
        title: 'Biology: Volume 1',
        subtitle: 'Cells, Nutrition & Transport',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_1_Cells_Nutrition_and_Transport.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.3 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'biology_vol_2',
        title: 'Biology: Volume 2',
        subtitle: 'Coordination, Reproduction & Growth',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_2_Coordination_Reproduction_and_Growth.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'biology_vol_3',
        title: 'Biology: Volume 3',
        subtitle: 'Heredity, Evolution, Ecology & Applied Biology',
        subject: 'Biology',
        assetPath:
            'assets/materials/volumes/JAMB_Biology_Volume_3_Heredity_Evolution_Ecology_and_Applied_Biology.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.3 MB',
        tag: 'Biology',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Chemistry Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'chemistry_vol_1',
        title: 'Chemistry: Volume 1',
        subtitle: 'Matter, Atoms & Bonding',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_1_Matter_Atoms_and_Bonding.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.0 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'chemistry_vol_2',
        title: 'Chemistry: Volume 2',
        subtitle: 'Physical Chemistry',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_2_Physical_Chemistry.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'chemistry_vol_3',
        title: 'Chemistry: Volume 3',
        subtitle: 'Inorganic Chemistry',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_3_Inorganic_Chemistry.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Chemistry',
      ),
      const StudyMaterial(
        id: 'chemistry_vol_4',
        title: 'Chemistry: Volume 4',
        subtitle: 'Organic Chemistry & Practical',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/volumes/JAMB_Chemistry_Volume_4_Organic_Chemistry_and_Practical.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Chemistry',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Commerce Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'commerce_vol_1',
        title: 'Commerce: Volume 1',
        subtitle: 'The Business World',
        subject: 'Commerce',
        assetPath:
            'assets/materials/volumes/JAMB_Commerce_Volume_1_The_Business_World.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Commerce',
      ),
      const StudyMaterial(
        id: 'commerce_vol_2',
        title: 'Commerce: Volume 2',
        subtitle: 'Money, the Market and the Wider World',
        subject: 'Commerce',
        assetPath:
            'assets/materials/volumes/JAMB_Commerce_Volume_2_Money_the_Market_and_the_Wider_World.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Commerce',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Computer Studies Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'computer_studies_vol_1',
        title: 'Computer Studies: Volume 1',
        subtitle: 'Computing Fundamentals and Practical Skills',
        subject: 'Computer Studies',
        assetPath:
            'assets/materials/volumes/JAMB_Computer_Studies_Volume_1_Computing_Fundamentals_and_Practical_Skills.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.7 MB',
        tag: 'Computer Studies',
      ),
      const StudyMaterial(
        id: 'computer_studies_vol_2',
        title: 'Computer Studies: Volume 2',
        subtitle: 'Problem Solving, Programming and Digital Society',
        subject: 'Computer Studies',
        assetPath:
            'assets/materials/volumes/JAMB_Computer_Studies_Volume_2_Problem_Solving_Programming_and_Digital_Society.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.7 MB',
        tag: 'Computer Studies',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Economics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'economics_vol_1',
        title: 'Economics: Volume 1',
        subtitle: 'The Market',
        subject: 'Economics',
        assetPath:
            'assets/materials/volumes/JAMB_Economics_Volume_1_The_Market.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Economics',
      ),
      const StudyMaterial(
        id: 'economics_vol_2',
        title: 'Economics: Volume 2',
        subtitle: 'The National Economy',
        subject: 'Economics',
        assetPath:
            'assets/materials/volumes/JAMB_Economics_Volume_2_The_National_Economy.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Economics',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Financial Accounting Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'financial_accounting_vol_1',
        title: 'Financial Accounting: Volume 1',
        subtitle: 'The Books, the Balances and the Statements',
        subject: 'Financial Accounting',
        assetPath:
            'assets/materials/volumes/JAMB_Financial_Accounting_Volume_1_The_Books_the_Balances_and_the_Statements.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'Accounting',
      ),
      const StudyMaterial(
        id: 'financial_accounting_vol_2',
        title: 'Financial Accounting: Volume 2',
        subtitle: 'The Factory, the Plan and the Missing Ledger',
        subject: 'Financial Accounting',
        assetPath:
            'assets/materials/volumes/JAMB_Financial_Accounting_Volume_2_The_Factory_the_Plan_and_the_Missing_Ledger.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Accounting',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Geography Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'geography_vol_1',
        title: 'Geography: Volume 1',
        subtitle: 'The Physical Environment and Map Work',
        subject: 'Geography',
        assetPath:
            'assets/materials/volumes/JAMB_Geography_Volume_1_The_Physical_Environment_and_Map_Work.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.8 MB',
        tag: 'Geography',
      ),
      const StudyMaterial(
        id: 'geography_vol_2',
        title: 'Geography: Volume 2',
        subtitle: 'People, Places and the Nigerian Space',
        subject: 'Geography',
        assetPath:
            'assets/materials/volumes/JAMB_Geography_Volume_2_People_Places_and_the_Nigerian_Space.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.0 MB',
        tag: 'Geography',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Government Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'government_vol_1',
        title: 'Government: Volume 1',
        subtitle: 'The State, the Constitution and the Organs of Government',
        subject: 'Government',
        assetPath:
            'assets/materials/volumes/JAMB_Government_Volume_1_The_State_the_Constitution_and_the_Organs_of_Government.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Government',
      ),
      const StudyMaterial(
        id: 'government_vol_2',
        title: 'Government: Volume 2',
        subtitle: 'The Nigerian Story, Emirs, Governors and Generals',
        subject: 'Government',
        assetPath:
            'assets/materials/volumes/JAMB_Government_Volume_2_The_Nigerian_Story_Emirs_Governors_and_Generals.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Government',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Literature in English Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'literature_in_english_vol_1',
        title: 'Literature in English: Volume 1',
        subtitle: 'The Principles',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/volumes/JAMB_Literature_in_English_Volume_1_The_Principles.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Literature',
      ),
      const StudyMaterial(
        id: 'literature_in_english_vol_2',
        title: 'Literature in English: Volume 2',
        subtitle: 'The Drama and the Prose',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/volumes/JAMB_Literature_in_English_Volume_2_The_Drama_and_the_Prose.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.0 MB',
        tag: 'Literature',
      ),
      const StudyMaterial(
        id: 'literature_in_english_vol_3',
        title: 'Literature in English: Volume 3',
        subtitle: 'The Poems and the Mock Papers',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/volumes/JAMB_Literature_in_English_Volume_3_The_Poems_and_the_Mock_Papers.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Literature',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Mathematics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'mathematics_vol_1',
        title: 'Mathematics: Volume 1',
        subtitle: 'Number and Numeration',
        subject: 'Mathematics',
        assetPath:
            'assets/materials/volumes/JAMB_Mathematics_Volume_1_Number_and_Numeration.pdf',
        category: MaterialCategory.volume,
        fileSize: '2.8 MB',
        tag: 'Mathematics',
      ),
      const StudyMaterial(
        id: 'mathematics_vol_2',
        title: 'Mathematics: Volume 2',
        subtitle: 'Complete Algebra',
        subject: 'Mathematics',
        assetPath:
            'assets/materials/volumes/JAMB_Mathematics_Volume_2_Complete_Algebra.pdf',
        category: MaterialCategory.volume,
        fileSize: '2.4 MB',
        tag: 'Mathematics',
      ),
      const StudyMaterial(
        id: 'mathematics_vol_3',
        title: 'Mathematics: Volume 3',
        subtitle: 'Geometry, Mensuration and Trigonometry',
        subject: 'Mathematics',
        assetPath:
            'assets/materials/volumes/JAMB_Mathematics_Volume_3_Geometry_Mensuration_and_Trigonometry.pdf',
        category: MaterialCategory.volume,
        fileSize: '2.4 MB',
        tag: 'Mathematics',
      ),
      const StudyMaterial(
        id: 'mathematics_vol_4',
        title: 'Mathematics: Volume 4',
        subtitle: 'Calculus, Statistics and Probability',
        subject: 'Mathematics',
        assetPath:
            'assets/materials/volumes/JAMB_Mathematics_Volume_4_Calculus_Statistics_and_Probability.pdf',
        category: MaterialCategory.volume,
        fileSize: '2.3 MB',
        tag: 'Mathematics',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Physical and Health Education Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'physical_and_health_education_vol_1',
        title: 'Physical and Health Education: Volume 1',
        subtitle: 'The Body, Fitness and Sport',
        subject: 'Physical and Health Education',
        assetPath:
            'assets/materials/volumes/JAMB_Physical_and_Health_Education_Volume_1_The_Body_Fitness_and_Sport.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.7 MB',
        tag: 'PHE',
      ),
      const StudyMaterial(
        id: 'physical_and_health_education_vol_2',
        title: 'Physical and Health Education: Volume 2',
        subtitle: 'Personal and Community Health',
        subject: 'Physical and Health Education',
        assetPath:
            'assets/materials/volumes/JAMB_Physical_and_Health_Education_Volume_2_Personal_and_Community_Health.pdf',
        category: MaterialCategory.volume,
        fileSize: '0.8 MB',
        tag: 'PHE',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Physics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'physics_vol_1',
        title: 'Physics: Volume 1',
        subtitle: 'Mechanics and Properties of Matter',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_1_Mechanics_and_Properties_of_Matter.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'physics_vol_2',
        title: 'Physics: Volume 2',
        subtitle: 'Waves, Sound and Light',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_2_Waves_Sound_and_Light.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'physics_vol_3',
        title: 'Physics: Volume 3',
        subtitle: 'Heat and Thermodynamics',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_3_Heat_and_Thermodynamics.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.3 MB',
        tag: 'Physics',
      ),
      const StudyMaterial(
        id: 'physics_vol_4',
        title: 'Physics: Volume 4',
        subtitle: 'Electricity, Magnetism and Modern Physics',
        subject: 'Physics',
        assetPath:
            'assets/materials/volumes/JAMB_Physics_Volume_4_Electricity_Magnetism_and_Modern_Physics.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.3 MB',
        tag: 'Physics',
      ),

      // Ã¢â€â‚¬Ã¢â€â‚¬ Use of English Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'use_of_english_vol_1',
        title: 'Use of English: Volume 1',
        subtitle: 'Structure and Lexis',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_1_Structure_and_Lexis.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'English',

      ),
      const StudyMaterial(
        id: 'use_of_english_vol_2',
        title: 'Use of English: Volume 2',
        subtitle: 'Comprehension, Summary and Oral English',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_2_Comprehension_Summary_and_Oral_English.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.1 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'use_of_english_vol_3',
        title: 'Use of English: Volume 3',
        subtitle: 'The Novel and Full Papers',
        subject: 'Use of English',
        assetPath:
            'assets/materials/volumes/JAMB_Use_of_English_Volume_3_The_Novel_and_Full_Papers.pdf',
        category: MaterialCategory.volume,
        fileSize: '1.2 MB',
        tag: 'English',
      ),
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
      // JAMB PAST-QUESTION PAPERS (13 papers, 10 subjects)
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
      // Ã¢â€â‚¬Ã¢â€â‚¬ Biology Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_biology_1983',
        title: 'Biology Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME Biology questions with answers',
        subject: 'Biology',
        assetPath:
            'assets/materials/past_questions/JAMB_Biology_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.7 MB',
        tag: 'Biology',
      ),
      const StudyMaterial(
        id: 'pq_biology_2010',
        title: 'Biology Past Questions 2010Ã¢â‚¬â€œ2018',
        subtitle: 'Recent UTME Biology questions with answers',
        subject: 'Biology',
        assetPath:
            'assets/materials/past_questions/JAMB_Biology_Past_Questions_2010-2018.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.1 MB',
        tag: 'Biology',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Chemistry Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_chemistry_1983',
        title: 'Chemistry Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME Chemistry questions with answers',
        subject: 'Chemistry',
        assetPath:
            'assets/materials/past_questions/JAMB_Chemistry_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.7 MB',
        tag: 'Chemistry',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Commerce Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_commerce_1994',
        title: 'Commerce Past Questions 1994Ã¢â‚¬â€œ2004',
        subtitle: 'UTME Commerce questions with answers',
        subject: 'Commerce',
        assetPath:
            'assets/materials/past_questions/JAMB_Commerce_Past_Questions_1994-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.9 MB',
        tag: 'Commerce',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Economics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_economics_2010',
        title: 'Economics Past Questions 2010Ã¢â‚¬â€œ2018',
        subtitle: 'Recent UTME Economics questions with answers',
        subject: 'Economics',
        assetPath:
            'assets/materials/past_questions/JAMB_Economics_Past_Questions_2010-2018.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.1 MB',
        tag: 'Economics',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Financial Accounting Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_finacc_1994',
        title: 'Financial Accounting Past Questions 1994Ã¢â‚¬â€œ2004',
        subtitle: 'UTME Financial Accounting questions with answers',
        subject: 'Financial Accounting',
        assetPath:
            'assets/materials/past_questions/JAMB_Financial_Accounting_Past_Questions_1994-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.0 MB',
        tag: 'Accounting',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Government Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_gov_1983',
        title: 'Government Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME Government questions with answers',
        subject: 'Government',
        assetPath:
            'assets/materials/past_questions/JAMB_Government_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.1 MB',
        tag: 'Government',
      ),
      const StudyMaterial(
        id: 'pq_gov_answers',
        title: 'Government Past Questions and Answers',
        subtitle: 'Full UTME Government practice set with solutions',
        subject: 'Government',
        assetPath:
            'assets/materials/past_questions/JAMB_Government_Past_Questions_and_Answers.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '2.3 MB',
        tag: 'Government',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Literature in English Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_literature_2010',
        title: 'Literature in English Past Questions 2010Ã¢â‚¬â€œ2018',
        subtitle: 'Recent UTME Literature questions with answers',
        subject: 'Literature in English',
        assetPath:
            'assets/materials/past_questions/JAMB_Literature_in_English_Past_Questions_2010-2018.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '0.9 MB',
        tag: 'Literature',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Mathematics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_maths_1983',
        title: 'Mathematics Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME Mathematics questions with answers',
        subject: 'Mathematics',
        assetPath:
            'assets/materials/past_questions/JAMB_Mathematics_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.7 MB',
        tag: 'Mathematics',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Physics Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_physics_1983',
        title: 'Physics Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME Physics questions with answers',
        subject: 'Physics',
        assetPath:
            'assets/materials/past_questions/JAMB_Physics_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '2.0 MB',
        tag: 'Physics',
      ),
      // Ã¢â€â‚¬Ã¢â€â‚¬ Use of English Ã¢â€â‚¬Ã¢â€â‚¬
      const StudyMaterial(
        id: 'pq_english_1983',
        title: 'Use of English Past Questions 1983Ã¢â‚¬â€œ2004',
        subtitle: 'Two decades of UTME English questions with answers',
        subject: 'Use of English',
        assetPath:
            'assets/materials/past_questions/JAMB_Use_of_English_Past_Questions_1983-2004.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '1.4 MB',
        tag: 'English',
      ),
      const StudyMaterial(
        id: 'pq_english_complete',
        title: 'Use of English Past Questions Ã¢â‚¬â€ Complete',
        subtitle: 'Full UTME English practice collection with answers',
        subject: 'Use of English',
        assetPath:
            'assets/materials/past_questions/JAMB_Use_of_English_Past_Questions_Complete.pdf',
        category: MaterialCategory.pastQuestion,
        fileSize: '3.6 MB',
        tag: 'English',
      ),
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
      // POST-UTME SCREENING PAST QUESTIONS (Top Nigerian Universities)
      // Ã¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢ÂÃ¢â€¢Â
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
        id: 'putme_futa_che',
        title: 'FUTA Post-UTME Chemistry Questions & Answers',
        subtitle:
            'Federal University of Technology Akure Chemistry Screening',
        subject: 'Chemistry',
        institution: 'FUTA',
        assetPath:
            'assets/materials/post_utme/FUTA-POst-UTME-chemistry-questions (1).pdf',
        category: MaterialCategory.postUtme,
        fileSize: '0.3 MB',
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
    return _freeFirst(
      getAllMaterials().where((m) => m.category == category).toList(),
    );
  }

  List<StudyMaterial> _freeFirst(List<StudyMaterial> items) => items;

  List<StudyMaterial> search(String query) {
    if (query.trim().isEmpty) return getAllMaterials();
    final q = query.toLowerCase().trim();
    final matches = getAllMaterials().where((m) {
      return m.title.toLowerCase().contains(q) ||
          m.subtitle.toLowerCase().contains(q) ||
          m.subject.toLowerCase().contains(q) ||
          (m.institution?.toLowerCase().contains(q) ?? false) ||
          m.tag.toLowerCase().contains(q);
    }).toList();
    return _freeFirst(matches);
  }
}
