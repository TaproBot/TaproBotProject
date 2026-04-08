import React from 'react';

const BotAvatar = ({ emotion }) => {
  // Map emotion to icon
  const getIcon = () => {
    switch (emotion) {
      case 'happy':
        return '😊';
      case 'confused':
        return '🤔';
      case 'thinking':
        return '⏳';
      default:
        return '🤖';
    }
  };

  return (
    <div className={`bot-avatar ${emotion}`}>
      {getIcon()}
    </div>
  );
};

export default BotAvatar;
