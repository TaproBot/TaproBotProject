import React, { useState, useRef, useEffect } from 'react';
import BotAvatar from './components/BotAvatar';
import ChatBubble from './components/ChatBubble';
import { sendMessageToBackend, sendLearningFeedback } from './services/mockApi';

function App() {
  const [messages, setMessages] = useState([
    { id: 1, text: "Hello! I am WanderBot. Where are you dreaming of traveling?", isBot: true }
  ]);
  const [inputValue, setInputValue] = useState('');
  const [botEmotion, setBotEmotion] = useState('neutral');
  const [isTyping, setIsTyping] = useState(false);
  const chatHistoryRef = useRef(null);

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
    const userMessage = { id: Date.now(), text: userText, isBot: false };
    
    setMessages(prev => [...prev, userMessage]);
    setInputValue('');
    setIsTyping(true);
    setBotEmotion('thinking');

    try {
      // Call our mock API
      const response = await sendMessageToBackend(userText);
      
      setIsTyping(false);
      setBotEmotion(response.emotion);
      
      setMessages(prev => [...prev, {
        id: Date.now() + 1,
        text: response.reply,
        isBot: true,
        isUnrecognized: response.isUnrecognized,
        originalQuery: response.originalQuery
      }]);
      
      // Reset emotion to neutral after 5 seconds
      setTimeout(() => setBotEmotion('neutral'), 5000);
    } catch (error) {
      console.error('Error sending message:', error);
      setIsTyping(false);
      setBotEmotion('confused');
      setMessages(prev => [...prev, { id: Date.now(), text: "I'm having trouble connecting...", isBot: true }]);
    }
  };

  const handleLearn = async (originalQuery, newResponse) => {
    setIsTyping(true);
    setBotEmotion('thinking');

    try {
      const resp = await sendLearningFeedback(originalQuery, newResponse);
      setIsTyping(false);
      setBotEmotion('happy');
      
      setMessages(prev => [...prev, {
        id: Date.now(),
        text: resp.message,
        isBot: true
      }]);
      
      setTimeout(() => setBotEmotion('neutral'), 3000);
    } catch (error) {
      console.error('Error sending learning feedback:', error);
      setIsTyping(false);
    }
  };

  return (
    <div className={`app-container state-${botEmotion}`}>
      <div className="chat-header">
        <BotAvatar emotion={botEmotion} />
        <div className="header-info">
          <h1>WanderBot AI</h1>
          <p>{isTyping ? 'Typing...' : 'Online'}</p>
        </div>
      </div>

      <div className="chat-history" ref={chatHistoryRef}>
        {messages.map((msg) => (
          <ChatBubble 
            key={msg.id} 
            message={msg} 
            isBot={msg.isBot} 
            isUnrecognized={msg.isUnrecognized}
            onLearn={handleLearn}
          />
        ))}
      </div>

      <div className="chat-input-area">
        <form className="input-form" onSubmit={handleSendMessage}>
          <input 
            type="text" 
            placeholder="E.g. What packages do you have to Sigiriya?" 
            value={inputValue}
            onChange={(e) => setInputValue(e.target.value)}
            disabled={isTyping}
          />
          <button type="submit" disabled={isTyping || !inputValue.trim()}>
            ➤
          </button>
        </form>
      </div>
    </div>
  );
}

export default App;
