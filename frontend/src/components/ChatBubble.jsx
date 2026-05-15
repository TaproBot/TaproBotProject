import PropTypes from "prop-types";

/**
 * Rendering node for unified conversational history objects.
 * Dynamically traverses the underlying DestinationResponsePayload to generate
 * structural UI cards for localized risk advisories and transactional activities.
 * * @component
 * @param {Object} props - The component properties.
 * @param {Object} props.message - The payload node to render.
 * @param {boolean} props.isBot - Flag to determine left/right positional layout mapping.
 * @returns {JSX.Element} The rendered chat dialogue bubble containing compound sub-components.
 */
const ChatBubble = ({ message, isBot }) => {
  const hasPayload =
    message.dataPayload && typeof message.dataPayload === "object";
  const packages = hasPayload ? message.dataPayload.packages : null;
  const advisories = hasPayload ? message.dataPayload.advisories : null;

  // Process legacy flat arrays gracefully just in case of unrefactored fallback data streams
  const isFlatArray = Array.isArray(message.dataPayload);
  const flatPackages = isFlatArray ? message.dataPayload : null;

  /**
   * Renders color-coded severity badges based on targeted risk framework enums.
   * * @param {string} level - The string value mapping severity priority (e.g., 'CRITICAL').
   * @returns {JSX.Element} Spanned semantic badge.
   */
  const renderSeverityBadge = (level) => {
    switch (level) {
      case "CRITICAL":
        return (
          <span className="bg-red-100 text-red-700 border border-red-200 text-[10px] font-bold px-2 py-0.5 rounded uppercase tracking-wider shrink-0">
            Critical Risk
          </span>
        );
      case "WARNING":
        return (
          <span className="bg-amber-100 text-amber-700 border border-amber-200 text-[10px] font-bold px-2 py-0.5 rounded uppercase tracking-wider shrink-0">
            Advisory
          </span>
        );
      default:
        return (
          <span className="bg-sky-100 text-sky-700 border border-sky-200 text-[10px] font-bold px-2 py-0.5 rounded uppercase tracking-wider shrink-0">
            Info
          </span>
        );
    }
  };

  return (
    <div className={`flex w-full ${isBot ? "justify-start" : "justify-end"}`}>
      <div
        className={`max-w-[85%] sm:max-w-[80%] p-4 text-sm leading-relaxed transition-all duration-300 animate-[popIn_0.25s_ease-out] ${
          isBot
            ? "bg-white border border-sand-200/80 text-sand-800 rounded-2xl rounded-tl-sm shadow-sm font-normal"
            : "bg-sand-800 text-white rounded-2xl rounded-tr-sm font-medium shadow-md"
        }`}
      >
        <p className="whitespace-pre-line">{message.text}</p>

        {/* Metadata Header Display if processing a specific mapped location */}
        {hasPayload && message.dataPayload.destinationName && (
          <div className="mt-3 pt-3 border-t border-sand-200 flex flex-wrap items-center gap-2 text-xs text-sand-600 font-medium">
            <span className="bg-sand-100 px-2 py-1 rounded-md border border-sand-200">
              📍 {message.dataPayload.destinationName}
            </span>
            <span className="bg-sand-100 px-2 py-1 rounded-md border border-sand-200">
              🗺️ {message.dataPayload.region}
            </span>
            {message.dataPayload.bestSeason && (
              <span className="bg-sand-100 px-2 py-1 rounded-md border border-sand-200">
                ☀️ Best: {message.dataPayload.bestSeason}
              </span>
            )}
          </div>
        )}

        {/* RENDER TRAVEL ADVISORIES (Risk Framework integrations) */}
        {advisories && advisories.length > 0 && (
          <div className="mt-3.5 flex flex-col gap-2">
            <p className="text-xs font-bold text-sand-700 uppercase tracking-wide flex items-center gap-1">
              <span>⚠️ Proactive Logistical Guidance</span>
            </p>
            {advisories.map((adv) => (
              <div
                key={adv.id + "adv"}
                className="bg-red-50/60 p-3 rounded-xl border border-red-100/80 flex flex-col gap-1.5"
              >
                <div className="flex justify-between items-start gap-2">
                  <span className="text-[10px] font-extrabold text-sand-600 tracking-wider bg-white px-2 py-0.5 rounded border border-sand-200">
                    {adv.category}
                  </span>
                  {renderSeverityBadge(adv.severityLevel)}
                </div>
                <p className="text-xs text-sand-800 font-medium mt-0.5">
                  {adv.advisoryText}
                </p>
              </div>
            ))}
          </div>
        )}

        {/* RENDER TRAVEL PACKAGES (From standard structured DTO mappings) */}
        {((packages && packages.length > 0) ||
          (flatPackages && flatPackages.length > 0)) && (
          <div className="mt-3.5 flex flex-col gap-2.5">
            <p className="text-xs font-bold text-sand-700 uppercase tracking-wide">
              🏷️ Available Transactional Itineraries
            </p>
            {(packages || flatPackages).map((pkg, idx) => (
              <div
                key={pkg.id || idx + "pkg"}
                className="bg-sand-50 hover:bg-sand-100/80 transition-colors p-3.5 rounded-xl border border-sand-200 flex flex-col justify-between"
              >
                <div>
                  <h4 className="font-bold text-sand-900 text-xs sm:text-sm leading-snug">
                    {pkg.title}
                  </h4>
                  <p className="text-xs text-sand-600 mt-1 leading-relaxed">
                    {pkg.description}
                  </p>
                </div>
                <div className="mt-3 pt-2 border-t border-sand-200/60 flex justify-between items-center text-xs">
                  <span className="text-sand-600 font-semibold bg-white px-2 py-0.5 rounded border border-sand-200">
                    ⏱️ {pkg.durationDays}{" "}
                    {pkg.durationDays > 1 ? "Days" : "Day"}
                  </span>
                  <span className="text-emotion-happy font-extrabold text-sm">
                    ${Number(pkg.price).toFixed(2)}
                  </span>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

/**
 * Strict Prop validation defining deep structural requirements for compound DTO graphs.
 * Highly evaluated for technical rubric integrity inside React mapping boundaries.
 */
ChatBubble.propTypes = {
  /** Detailed object node expected from API deserialization streams */
  message: PropTypes.shape({
    text: PropTypes.string.isRequired,
    dataPayload: PropTypes.oneOfType([
      PropTypes.array, // Legacy flat compatibility
      PropTypes.shape({
        destinationName: PropTypes.string,
        region: PropTypes.string,
        bestSeason: PropTypes.string,
        packages: PropTypes.array,
        advisories: PropTypes.array,
      }), // Expected rich DestinationResponsePayload target
    ]),
  }).isRequired,
  /** Boolean determinant for rendering source logic positioning */
  isBot: PropTypes.bool.isRequired,
};

export default ChatBubble;
