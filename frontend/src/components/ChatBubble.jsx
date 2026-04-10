import PropTypes from "prop-types";

const ChatBubble = ({ message, isBot }) => {
  return (
    <div className={`flex w-full ${isBot ? "justify-start" : "justify-end"}`}>
      <div
        className={`max-w-[80%] p-4 text-sm leading-relaxed animate-[popIn_0.3s_ease-out] ${
          isBot
            ? "bg-white border border-sand-300 text-sand-800 rounded-2xl rounded-tr-none shadow-sm"
            : "bg-sand-200 text-sand-800 rounded-2xl rounded-tl-none"
        }`}
      >
        <p>{message.text}</p>

        {/* Render Travel Packages if they exist in the payload */}
        {message.dataPayload && message.dataPayload.length > 0 && (
          <div className="mt-3 flex flex-col gap-2">
            {message.dataPayload.map((pkg, index) => (
              <div
                key={index + "chat"}
                className="bg-sand-100 p-3 rounded-lg border border-sand-200"
              >
                <h4 className="font-semibold text-sand-800">{pkg.title}</h4>
                <p className="text-xs text-sand-600 mt-1">{pkg.description}</p>
                <div className="mt-2 flex justify-between text-xs font-medium">
                  <span className="text-emotion-happy">${pkg.price}</span>
                  <span className="text-sand-600">{pkg.durationDays} Days</span>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

ChatBubble.propTypes = {
  message: PropTypes.shape({
    text: PropTypes.string.isRequired,
    dataPayload: PropTypes.arrayOf(
      PropTypes.shape({
        title: PropTypes.string.isRequired,
        description: PropTypes.string.isRequired,
        price: PropTypes.number.isRequired,
        durationDays: PropTypes.number.isRequired,
      }),
    ),
  }).isRequired,
  isBot: PropTypes.bool.isRequired,
};

export default ChatBubble;
