import React, { useState } from 'react';

const ChatBubble = ({ message, isBot, isUnrecognized, onLearn }) => {
  const [learningInput, setLearningInput] = useState('');

  const handleLearnSubmit = (e) => {
    e.preventDefault();
    if (learningInput.trim()) {
      onLearn(message.originalQuery, learningInput.trim());
    }
  };

  return (
    <div className={`chat-bubble-wrapper ${isBot ? 'bot' : 'user'}`}>
      <div className={`chat-bubble ${isBot ? 'bot' : 'user'}`}>
        <p>{message.text}</p>
        
        {/* Active Learning Form rendered inside the bubble if bot is confused 
        {isBot && isUnrecognized && (
          <form className="learn-form" onSubmit={handleLearnSubmit}>
            <p>Teach me what to answer:</p>
            <input 
              type="text" 
              value={learningInput} 
              onChange={(e) => setLearningInput(e.target.value)} 
              placeholder="Type the correct response..."
              required
            />
            <button type="submit">Save to Knowledge Base</button>
          </form>
        )}
        */}
      </div>
    </div>
  );
};

export default ChatBubble;
