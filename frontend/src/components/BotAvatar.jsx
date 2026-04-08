import React from 'react';
import PropTypes from 'prop-types';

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

BotAvatar.propTypes = {
  emotion: PropTypes.string.isRequired,
};

export default BotAvatar;
