import PropTypes from "prop-types";

/**
 * Pure presentational component that maps textual emotional themes
 * into corresponding icon layouts, background colors, and CSS animations.
 * * @component
 * @param {Object} props - The component properties.
 * @param {string} props.emotion - The current semantic emotional theme (e.g., "happy", "thinking").
 * @returns {JSX.Element} The rendered avatar node.
 */
const BotAvatar = ({ emotion }) => {
  /**
   * Derives specific visual state utilities based on switch evaluation.
   * * @returns {Object} An object containing Tailwind classes and unicode icons.
   */
  const getAvatarConfig = () => {
    switch (emotion) {
      case "happy":
        return {
          bg: "bg-emotion-happy text-white scale-105 shadow-md shadow-emotion-happy/30",
          icon: "✨",
        };
      case "confused":
        return {
          bg: "bg-emotion-confused text-white animate-gentleShake shadow-sm",
          icon: "👀",
        };
      case "thinking":
        return {
          bg: "bg-emotion-thinking text-white animate-pulse shadow-sm",
          icon: "⏳",
        };
      default:
        return {
          bg: "bg-sand-200 text-sand-800 text-white shadow-sm hover:scale-105 transition-transform",
          icon: "🤖",
        };
    }
  };

  const config = getAvatarConfig();

  return (
    <div
      className={`w-10 h-10 sm:w-11 sm:h-11 rounded-2xl flex justify-center items-center text-lg sm:text-xl transition-all duration-300 ease-out select-none shrink-0 border border-white/20 ${config.bg}`}
    >
      {config.icon}
    </div>
  );
};

/**
 * Prop validation boundary mapped against valid string formats.
 */
BotAvatar.propTypes = {
  /** Expected semantic string mapping visual output states */
  emotion: PropTypes.string,
};

export default BotAvatar;
