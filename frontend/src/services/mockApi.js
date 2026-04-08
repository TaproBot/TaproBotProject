// This simulates the Java Spring Boot Backend during frontend development.

const delay = (ms) => new Promise(resolve => setTimeout(resolve, ms));

// Simulated Database / Knowledge Base
const knowledgeBase = {
  "hello": { reply: "Ayubowan! Welcome to Sri Lanka. How can I assist with your travel plans today?", emotion: "happy" },
  "hi": { reply: "Ayubowan! Welcome to Sri Lanka. How can I assist with your travel plans today?", emotion: "happy" },
  "visa": { reply: "Visa procedures periodically shift. Please obtain the mandatory Electronic Travel Authorization (ETA) online prior to arrival to bypass extensive queues.", emotion: "thinking" },
  "weather": { reply: "Sri Lanka experiences dual monsoon seasons. It is highly recommended to pivot to the East Coast during July and August to avoid the torrential South Coast rain.", emotion: "thinking" },
  "tuktuk": { reply: "Always agree on a price beforehand or use local ride-hailing applications like PickMe or Uber for transparent, metered fares.", emotion: "thinking" },
  "train": { reply: "The scenic Kandy-Ella railway journey is massively oversubscribed. Book 1st or 2nd class advance tickets via online portals like 12Go Asia instead of relying on unreserved 3rd class tickets.", emotion: "thinking" },
  "temple": { reply: "It is illegal to mistreat Buddhist images. You must strictly cover any tattoos and wear knee-covering clothing before visiting sites in the Cultural Triangle.", emotion: "confused" },
  "dengue": { reply: "The region experiences high rates of mosquito-borne illnesses, particularly dengue fever. Use high-DEET repellents.", emotion: "confused" },
  "sigiriya": { reply: "We have an amazing Sigiriya Rock Fortress Admission package for $30.00! Explore this iconic historical site in the Cultural Triangle.", emotion: "happy" },
  "safari": { reply: "We offer a Transparent Yala Safari package for $85.00. This explicitly separates official park entrance fees from private jeep costs to prevent financial exploitation.", emotion: "happy" },
  "beach": { reply: "For beaches, I suggest the Southern Coast Beach Resort in Galle for $150.00, or pivot to the East Coast Monsoon Pivot in Trincomalee for $120.00 during rainy seasons.", emotion: "happy" },
  "thank you": { reply: "You are very welcome! Let me know if you need any more Sri Lankan travel advice.", emotion: "happy" },
  "thanks": { reply: "You're welcome! Happy travels.", emotion: "happy" }
};

export const sendMessageToBackend = async (text) => {
  // Simulate network latency (between 600ms and 1500ms)
  const latency = Math.floor(Math.random() * 900) + 600;
  await delay(latency);

  const normalizedText = text.toLowerCase().trim();

  // Keyword extraction simulation
  let matchedKeyword = null;
  for (const keyword of Object.keys(knowledgeBase)) {
    if (normalizedText.includes(keyword)) {
      matchedKeyword = keyword;
      break;
    }
  }

  // Active Machine Learning trigger (Intent Unrecognized)
  if (!matchedKeyword) {
    return {
      reply: `I'm sorry, I don't have information about that yet.`,
      emotion: "confused",
      isUnrecognized: true,
      originalQuery: text
    };
  }

  // Intent Matched
  const responseData = knowledgeBase[matchedKeyword];
  return {
    reply: responseData.reply,
    emotion: responseData.emotion,
    isUnrecognized: false
  };
};

export const sendLearningFeedback = async (originalQuery, newResponse) => {
  await delay(800); // simulate latency
  
  // Update internal mock memory
  knowledgeBase[originalQuery.toLowerCase()] = {
    reply: newResponse,
    emotion: "happy"
  };

  return {
    status: "Success",
    message: "Knowledge Base updated. I will remember this for next time!"
  };
};
