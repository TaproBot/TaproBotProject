import React from "react";
import PropTypes from "prop-types";

const BotAvatar = ({ emotion }) => {
  const getAvatarStyles = () => {
    switch (emotion) {
      case "happy":
        return "bg-emotion-happy text-white scale-105";
      case "confused":
        return "bg-emotion-confused text-white animate-gentleShake";
      case "thinking":
        return "bg-emotion-thinking text-white animate-pulse";
      default:
        return "bg-sand-200 text-sand-800";
    }
  };

  const getIcon = () => {
    switch (emotion) {
      case "happy":
        return "😊";
      case "confused":
        return "🤔";
      case "thinking":
        return "⏳";
      default:
        return "🤖";
    }
  };

  return (
    <div
      className={`w-12 h-12 rounded-full flex justify-center items-center text-2xl shadow-sm transition-all duration-500 ease-out ${getAvatarStyles()}`}
    >
      {getIcon()}
    </div>
  );
};

BotAvatar.propTypes = {
  emotion: PropTypes.string,
};

export default BotAvatar;
