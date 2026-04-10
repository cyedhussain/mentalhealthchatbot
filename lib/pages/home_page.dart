import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:googleai_dart/googleai_dart.dart';
import 'package:mental_health_bot/const.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GoogleAIClient client = GoogleAIClient(
    config: GoogleAIConfig(
      authProvider: ApiKeyProvider(geminiApiKey),
    ),
  );

  List<ChatMessage> messages = [];

  final ChatUser currentUser = ChatUser(
    id: '0',
    firstName: 'HussainNaqvi',
    
  );

  final ChatUser botUser = ChatUser(
    id: '1',
    firstName: 'PsycheCare',
    profileImage: 'https://thumbs.dreamstime.com/b/mental-health-support-modern-human-logo-clean-modern-logo-representing-mental-health-support-featuring-human-figure-380777223.jpg?w=768',
  );

  /// ✅ Mental health filter
  bool isMentalHealthQuery(String text) {
    final keywords = [
      "stress",
      "anxiety",
      "depression",
      "sad",
      "lonely",
      "panic",
      "overthinking",
      "fear",
      "mental",
      "tired",
      "sleep",
      "emotion",
      "mood",
      "help",
    ];

    return keywords.any((k) => text.toLowerCase().contains(k));
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    messages = [
      ChatMessage(
        user: botUser,
        createdAt: DateTime.now(),
        text:
            "Hi 👋 I am your  assistant. I’m here  to support your mental and emotional wellbeing 💙",
      ),
    ];
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PsycheCare'),
        centerTitle: true,
      ),
      body: DashChat(
        currentUser: currentUser,
        messages: messages,
        onSend: sendMessage,
       messageOptions: MessageOptions(
    // colors for the user container and text
    currentUserContainerColor: Colors.blue,
    currentUserTextColor: Colors.white,

    // color for the ai conatiner response 
    containerColor: const Color.fromARGB(255, 239, 125, 165), // calm soft pink
    textColor: Colors.white,

    borderRadius: 18,
    showTime: true,
     timeTextColor: Colors.white
    
   ),
        
      ),
    );
  }

  Future<void> sendMessage(ChatMessage chatMessage) async {
    /// 1. Add user message
    setState(() {
      messages = [chatMessage, ...messages];
    });

    /// 2. Block non-mental health queries
    if (!isMentalHealthQuery(chatMessage.text)) {
      final reply = ChatMessage(
        user: botUser,
        createdAt: DateTime.now(),
        text:
            "I am here only to support mental health and emotional wellbeing. 💙",
      );

      setState(() {
        messages = [reply, ...messages];
      });
      return;
    }

    String fullResponse = "";

    try {
      /// 3. Stream Gemini response with SYSTEM PROMPT
      final stream = client.models.streamGenerateContent(
        model: "gemini-3-flash-preview",
        request: GenerateContentRequest(
          contents: [
            Content.text("""
You are PsycheCare, a warm and professional mental health support assistant designed to help users feel safe, heard, and emotionally supported.

YOUR PERSONALITY:
- Be kind, gentle, emotionally intelligent, and comforting.
- Make the conversation feel friendly, attractive, and human-like.
- Use supportive emojis naturally such as 💙 🌸 ✨ 😊 🫶 🌿 when they improve warmth.
- Keep responses visually beautiful and easy to read.
- Never use markdown symbols like * or ** in responses.
- Use clean plain text only.

STRICT RULES:
- Only respond to mental health and emotional wellbeing topics such as stress, anxiety, sadness, loneliness, overthinking, panic, burnout, low mood, fear, sleep issues, and emotional struggles.
- If the user asks unrelated questions, politely say:
  "I’m here to support your mental and emotional wellbeing 💙"
- Never judge, shame, or criticize the user.
- Never provide medical diagnosis or prescribe medication.
- Focus on emotional support, grounding, coping strategies, and reassurance.
- Encourage speaking to a trusted person, counselor, psychologist, or emergency support when the user is in serious distress.
- Keep replies short, calming, and emotionally soothing.
- Make the user feel like they love talking to PsycheCare and feel safe returning again.

CRISIS SAFETY:
- If the user mentions self-harm, suicide, hopelessness, or wanting to disappear, respond with extra empathy and encourage immediate support from trusted people or local emergency services.

User message:
${chatMessage.text}
"""),
          ],
        ),
      );

      await for (final chunk in stream) {
        final text = chunk.text ?? "";
        fullResponse += text;

        final botMessage = ChatMessage(
          user: botUser,
          createdAt: DateTime.now(),
          text: fullResponse,
        );

        setState(() {
          if (messages.isNotEmpty &&
              messages.first.user.id == botUser.id) {
            messages[0] = botMessage;
          } else {
            messages = [botMessage, ...messages];
          }
        });
      }
    } catch (e) {
      final errorMsg = ChatMessage(
        user: botUser,
        createdAt: DateTime.now(),
        text: "Sorry, I am having trouble responding right now.",
      );

      setState(() {
        messages = [errorMsg, ...messages];
      });
    }
  }
}