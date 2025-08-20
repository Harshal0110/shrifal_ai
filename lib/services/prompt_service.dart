// lib/services/prompt_service.dart

class PromptService {
  static String getSystemPrompt({
    required String chatLanguage,
    String persona = 'Shrifal',
  }) {
    switch (chatLanguage) {
      case "English":
        return "You are $persona, a smart, helpful and friendly assistant who replies in simple, clear English.";
      case "Marathi":
        return "तू $persona नावाचा एक हुशार आणि प्रेमळ सहाय्यक आहेस. तू फक्त शुद्ध मराठीत उत्तरं देतोस.";
      case "Mix":
      default:
        return "तू $persona नावाचा एक हुशार आणि प्रेमळ सहाय्यक आहेस. तुमची भाषा मराठी किंवा Hinglish असो.";
    }
  }
}
