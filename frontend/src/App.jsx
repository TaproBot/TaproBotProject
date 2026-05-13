import { useState, useRef, useEffect } from "react";
import BotAvatar from "./components/BotAvatar";
import ChatBubble from "./components/ChatBubble";
import AdminPanel from "./components/AdminPanel";

const apiUrl = import.meta.env.VITE_BACKEND_BASE_URL;

function App() {
  const [showAdmin, setShowAdmin] = useState(false);
  const [inputValue, setInputValue] = useState("");
  const [botEmotion, setBotEmotion] = useState("neutral");
  const [isTyping, setIsTyping] = useState(false);
  const chatHistoryRef = useRef(null);

  // Initialize state securely from localStorage
  const [messages, setMessages] = useState(() => {
    const savedChat = localStorage.getItem("taprobot_history");
    if (savedChat) {
      try {
        return JSON.parse(savedChat);
      } catch (e) {
        console.error("Failed to parse local history", e);
      }
    }
    return [
      {
        id: 1,
        text: "Ayubowan! I am TaproBot. How can I help you navigate Sri Lanka today?",
        isBot: true,
        dataPayload: null,
      },
    ];
  });

  // Synchronize history persists and manage auto-scrolling cleanly
  useEffect(() => {
    localStorage.setItem("taprobot_history", JSON.stringify(messages));
    if (chatHistoryRef.current) {
      chatHistoryRef.current.scrollTo({
        top: chatHistoryRef.current.scrollHeight,
        behavior: "smooth",
      });
    }
  }, [messages, botEmotion]);

  const handleSendMessage = async (e) => {
    e.preventDefault();
    if (!inputValue.trim() || isTyping) return;

    const userText = inputValue.trim();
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
      const response = await fetch(`${apiUrl}/chat`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: userText, metadata: null }),
      });

      if (!response.ok) throw new Error("Server synchronization failure");
      const data = await response.json();

      // Directly map backend emotional tags to the UI design system
      let mappedEmotion = "neutral";
      if (data.emotionalTheme === "POSITIVE") mappedEmotion = "happy";
      if (data.emotionalTheme === "APOLOGETIC") mappedEmotion = "confused";

      setBotEmotion(mappedEmotion);
      setMessages((prev) => [
        ...prev,
        {
          id: Date.now() + 1,
          text: data.text,
          dataPayload: data.dataPayload, // Now receives the rich destination graph object
          isBot: true,
        },
      ]);

      // Gracefully return to base posture after execution window
      setTimeout(() => setBotEmotion("neutral"), 5000);
    } catch (error) {
      console.error("Transmission error:", error);
      setBotEmotion("confused");
      setMessages((prev) => [
        ...prev,
        {
          id: Date.now() + 1,
          text: "I am having trouble routing to the primary backend server. Please verify standard network connectivity.",
          isBot: true,
          dataPayload: null,
        },
      ]);
    } finally {
      setIsTyping(false);
    }
  };

  const getShadowColor = () => {
    if (botEmotion === "happy") return "shadow-emotion-happy/20";
    if (botEmotion === "confused") return "shadow-emotion-confused/25";
    if (botEmotion === "thinking") return "shadow-emotion-thinking/20";
    return "shadow-sand-600/15";
  };

  return (
    <div className="bg-sand-100 min-h-screen flex items-center justify-center p-4 selection:bg-sand-300 selection:text-sand-800">
      <div
        className={`w-full max-w-lg h-[90vh] max-h-[820px] flex flex-col bg-white/70 backdrop-blur-xl border border-white/60 rounded-3xl shadow-2xl transition-all duration-500 relative overflow-hidden ${getShadowColor()}`}
      >
        {/* Superior Visual Header */}
        <div className="p-4 sm:p-5 border-b border-sand-200 flex items-center gap-3.5 bg-white/50 rounded-t-3xl z-10">
          <BotAvatar emotion={botEmotion} />
          <div className="flex-grow flex justify-between items-center">
            <div>
              <h1 className="text-lg sm:text-xl font-bold text-sand-800 tracking-tight">
                TaproBot AI
              </h1>
              <div className="flex items-center gap-1.5 mt-0.5">
                <span
                  className={`w-2 h-2 rounded-full ${
                    isTyping
                      ? "bg-emotion-thinking animate-pulse"
                      : "bg-emerald-500"
                  }`}
                />
                <p className="text-xs text-sand-600 font-medium">
                  {isTyping
                    ? "Synthesizing response..."
                    : "Systems Operational"}
                </p>
              </div>
            </div>
            <button
              onClick={() => setShowAdmin(true)}
              className="text-xs bg-sand-200/80 text-sand-800 hover:bg-sand-800 hover:text-white px-3 py-1.5 rounded-lg transition-all duration-200 font-semibold border border-sand-300/50 active:scale-95 shadow-sm"
            >
              Admin
            </button>
          </div>
        </div>

        {/* Dynamic Chat Traversal Stream */}
        <div
          className="flex-grow p-4 sm:p-5 overflow-y-auto flex flex-col gap-4 scrollbar-thin scrollbar-thumb-sand-300 scrollbar-track-transparent"
          ref={chatHistoryRef}
        >
          {messages.map((msg) => (
            <ChatBubble key={msg.id} message={msg} isBot={msg.isBot} />
          ))}
        </div>

        {/* Action Input Surface */}
        <div className="p-4 bg-white/60 border-t border-sand-200/80 backdrop-blur-sm">
          <form className="flex gap-2.5" onSubmit={handleSendMessage}>
            <input
              type="text"
              placeholder="Query routing, heritage sites, or transit logistics..."
              className="flex-grow px-4 py-3 rounded-xl border border-sand-300 bg-white/90 text-sand-800 text-sm focus:outline-none focus:border-sand-600 focus:ring-4 focus:ring-sand-200/50 transition-all placeholder:text-sand-400 font-medium"
              value={inputValue}
              onChange={(e) => setInputValue(e.target.value)}
              disabled={isTyping}
            />
            <button
              type="submit"
              disabled={isTyping || !inputValue.trim()}
              className="w-12 h-12 rounded-xl bg-sand-800 text-white flex justify-center items-center hover:bg-sand-700 active:scale-95 disabled:bg-sand-200 disabled:text-sand-400 disabled:cursor-not-allowed transition-all duration-200 shadow-md shrink-0"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                viewBox="0 0 24 24"
                fill="currentColor"
                className="w-5 h-5"
              >
                <path d="M3.478 2.404a.75.75 0 0 0-.926.941l2.432 7.905H13.5a.75.75 0 0 1 0 1.5H4.984l-2.432 7.905a.75.75 0 0 0 .926.94 60.519 60.519 0 0 0 18.445-8.986.75.75 0 0 0 0-1.218A60.517 60.517 0 0 0 3.478 2.404Z" />
              </svg>
            </button>
          </form>
        </div>

        {/* Modal Overlay Mapping */}
        {showAdmin && <AdminPanel onClose={() => setShowAdmin(false)} />}
      </div>
    </div>
  );
}

export default App;
