import { useState, useRef, useEffect } from "react";
import BotAvatar from "./components/BotAvatar";
import ChatBubble from "./components/ChatBubble";
import AdminPanel from "./components/AdminPanel";

const apiUrl = import.meta.env.VITE_BACKEND_BASE_URL; // backend URL

function App() {
  const [showAdmin, setShowAdmin] = useState(false); // <-- Admin visibility state

  // 1. Initialize state directly from localStorage if it exists
  const [messages, setMessages] = useState(() => {
    const savedChat = localStorage.getItem("wanderbot_history");
    if (savedChat) {
      return JSON.parse(savedChat);
    }
    // Default starting message if no history exists
    return [
      {
        id: 1,
        text: "Ayubowan! I am WanderBot. How can I help you navigate Sri Lanka today?",
        isBot: true,
        dataPayload: null,
      },
    ];
  });

  const [inputValue, setInputValue] = useState("");
  const [botEmotion, setBotEmotion] = useState("neutral");
  const [isTyping, setIsTyping] = useState(false);
  const chatHistoryRef = useRef(null);

  // 2. Automatically save the chat to localStorage every time 'messages' changes
  useEffect(() => {
    localStorage.setItem("wanderbot_history", JSON.stringify(messages));

    if (chatHistoryRef.current) {
      chatHistoryRef.current.scrollTop = chatHistoryRef.current.scrollHeight;
    }
  }, [messages, botEmotion]);

  // Auto-scroll to bottom
  useEffect(() => {
    if (chatHistoryRef.current) {
      chatHistoryRef.current.scrollTop = chatHistoryRef.current.scrollHeight;
    }
  }, [messages, botEmotion]);

  const handleSendMessage = async (e) => {
    e.preventDefault();
    if (!inputValue.trim()) return;

    const userText = inputValue;
    const userMessage = {
      id: Date.now(),
      text: userText,
      isBot: false,
      dataPayload: null,
    };

    setMessages((prev) => [...prev, userMessage]);
    setInputValue("");
    setIsTyping(true);
    setBotEmotion("thinking");

    try {
      // Connect to your real Spring Boot backend
      const response = await fetch(`${apiUrl}/chat`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ message: userText, metadata: null }),
      });

      const data = await response.json();
      setIsTyping(false);

      // Map Spring Boot emotional themes to Tailwind UI states
      let mappedEmotion = "neutral";
      if (data.emotionalTheme === "POSITIVE") mappedEmotion = "happy";
      if (data.emotionalTheme === "APOLOGETIC") mappedEmotion = "confused";

      setBotEmotion(mappedEmotion);

      setMessages((prev) => [
        ...prev,
        {
          id: Date.now() + 1,
          text: data.text, // The response text from DB
          dataPayload: data.dataPayload, // The travel packages array (if any)
          isBot: true,
        },
      ]);

      // Reset emotion to neutral after 5 seconds
      setTimeout(() => setBotEmotion("neutral"), 5000);
    } catch (error) {
      console.error("Error sending message:", error);
      setIsTyping(false);
      setBotEmotion("confused");
      setMessages((prev) => [
        ...prev,
        {
          id: Date.now(),
          text: "I'm having trouble connecting to the server. Is the backend running?",
          isBot: true,
          dataPayload: null,
        },
      ]);
    }
  };

  // Dynamic background shadow based on emotion
  const getShadowColor = () => {
    if (botEmotion === "happy") return "shadow-emotion-happy/20";
    if (botEmotion === "confused") return "shadow-emotion-confused/25";
    if (botEmotion === "thinking") return "shadow-emotion-thinking/20";
    return "shadow-sand-600/15";
  };

  return (
    <div className="bg-sand-100 min-h-screen flex items-center justify-center p-4">
      <div
        className={`w-full max-w-lg h-[90vh] max-h-[800px] flex flex-col bg-white/60 backdrop-blur-md border border-white/40 rounded-3xl shadow-2xl transition-all duration-500 ${getShadowColor()}`}
      >
        {/* Header */}
        <div className="p-5 border-b border-sand-200 flex items-center gap-4 bg-white/30 rounded-t-3xl">
          <BotAvatar emotion={botEmotion} />
          <div className="flex-grow flex justify-between items-center">
            <div>
              <h1 className="text-xl font-semibold text-sand-800">
                WanderBot AI
              </h1>
              <p className="text-sm text-sand-600 transition-colors duration-300">
                {isTyping ? "Typing..." : "Online"}
              </p>
            </div>
            <button
              onClick={() => setShowAdmin(true)}
              className="text-xs bg-sand-200 text-sand-800 px-3 py-1.5 rounded-md hover:bg-sand-300 transition font-medium"
            >
              Admin
            </button>
          </div>
        </div>

        {/* Chat History */}
        <div
          className="flex-grow p-5 overflow-y-auto flex flex-col gap-4 scrollbar-thin"
          ref={chatHistoryRef}
        >
          {messages.map((msg) => (
            <ChatBubble key={msg.id} message={msg} isBot={msg.isBot} />
          ))}
        </div>

        {/* Input Area */}
        <div className="p-5 bg-white/40 border-t border-sand-200 rounded-b-3xl">
          <form className="flex gap-3" onSubmit={handleSendMessage}>
            <input
              type="text"
              placeholder="E.g. What packages do you have to Sigiriya?"
              className="flex-grow px-5 py-3 rounded-full border border-sand-300 bg-white text-sand-800 focus:outline-none focus:border-sand-600 focus:ring-2 focus:ring-sand-300/50 transition-all"
              value={inputValue}
              onChange={(e) => setInputValue(e.target.value)}
              disabled={isTyping}
            />
            <button
              type="submit"
              disabled={isTyping || !inputValue.trim()}
              className="w-12 h-12 rounded-full bg-sand-800 text-white flex justify-center items-center hover:bg-sand-600 active:scale-95 disabled:bg-sand-300 disabled:cursor-not-allowed transition-all"
            >
              ➤
            </button>
          </form>
        </div>

        {/* Render the Admin Panel Modal */}
        {showAdmin && <AdminPanel onClose={() => setShowAdmin(false)} />}
      </div>
    </div>
  );
}

export default App;
