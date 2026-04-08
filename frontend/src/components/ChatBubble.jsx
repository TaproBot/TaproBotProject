import React from 'react';
import PropTypes from 'prop-types';

const ChatBubble = ({ message, isBot }) => {
  return (
    <div className={`chat-bubble-wrapper ${isBot ? 'bot' : 'user'}`}>
      <div className={`chat-bubble ${isBot ? 'bot' : 'user'}`}>
        <p>{message.text}</p>
      </div>
    </div>
  );
};

ChatBubble.propTypes = {
  message: PropTypes.shape({
    id: PropTypes.number.isRequired,
    text: PropTypes.string.isRequired,
  }).isRequired,
  isBot: PropTypes.bool.isRequired,
};

export default ChatBubble;
