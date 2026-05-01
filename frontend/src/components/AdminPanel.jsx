import { useState } from "react";
import PropTypes from "prop-types";

const apiUrl = import.meta.env.VITE_BACKEND_BASE_URL; // backend URL

const AdminPanel = ({ onClose }) => {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [passcode, setPasscode] = useState("");
  const [queries, setQueries] = useState([]);
  const [loading, setLoading] = useState(false);
  const [mappingInputs, setMappingInputs] = useState({});
  const [availableIntents, setAvailableIntents] = useState([]);

  // Security Check using the .env variable
  const handleLogin = (e) => {
    e.preventDefault();
    if (passcode === import.meta.env.VITE_ADMIN_PASSCODE) {
      setIsAuthenticated(true);
      fetchDashboardData();
    } else {
      alert("Incorrect Passcode");
      setPasscode("");
    }
  };

  const fetchDashboardData = async () => {
    setLoading(true);
    try {
      const [queriesRes, intentsRes] = await Promise.all([
        fetch(`${apiUrl}/admin/unrecognized`),
        fetch(`${apiUrl}/admin/intents`),
      ]);

      const queriesData = await queriesRes.json();
      const intentsData = await intentsRes.json();

      setQueries(queriesData);
      setAvailableIntents(intentsData);
    } catch (error) {
      console.error("Failed to fetch dashboard data", error);
    }
    setLoading(false);
  };

  const handleSelectChange = (id, value) => {
    setMappingInputs((prev) => ({ ...prev, [id]: value }));
  };

  const handleDelete = async (id) => {
    if (!globalThis.confirm("Are you sure you want to discard this query?"))
      return;

    try {
      await fetch(`${apiUrl}/admin/unrecognized/${id}`, {
        method: "DELETE",
      });
      setQueries(queries.filter((q) => q.id !== id));
    } catch (error) {
      console.error("Failed to delete", error);
    }
  };

  const handleTrain = async (id) => {
    const intentKeyword = mappingInputs[id];
    if (!intentKeyword)
      return alert("Please select an intent from the dropdown.");

    try {
      const response = await fetch(`${apiUrl}/admin/train`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ queryId: id, intentKeyword: intentKeyword }),
      });

      if (response.status === 409) {
        // 409 Conflict = Duplicate
        alert(
          "Duplicate Warning: The bot has already learned this exact phrase. Please discard it.",
        );
        return;
      }

      if (!response.ok) throw new Error("Training failed");

      setQueries(queries.filter((q) => q.id !== id));
      setMappingInputs((prev) => {
        const newState = { ...prev };
        delete newState[id];
        return newState;
      });
    } catch (error) {
      console.error("Failed to train model", error);
      alert("Something went wrong during training.");
    }
  };

  // The Login Screen
  if (!isAuthenticated) {
    return (
      <div className="absolute inset-0 bg-sand-800/90 backdrop-blur-md z-50 flex items-center justify-center rounded-3xl">
        <div className="bg-white p-8 rounded-2xl shadow-xl w-80 relative">
          <button
            onClick={onClose}
            className="absolute top-4 right-4 text-sand-600 hover:text-sand-800"
          >
            ✕
          </button>
          <h2 className="text-xl font-bold text-sand-800 mb-4 text-center">
            Admin Access
          </h2>
          <form onSubmit={handleLogin} className="flex flex-col gap-4">
            <input
              type="password"
              placeholder="Enter PIN"
              value={passcode}
              onChange={(e) => setPasscode(e.target.value)}
              className="px-4 py-2 border border-sand-300 rounded-lg text-center tracking-widest outline-none focus:border-sand-600"
              autoFocus
            />
            <button
              type="submit"
              className="bg-sand-800 text-white py-2 rounded-lg hover:bg-sand-600 transition"
            >
              Unlock
            </button>
          </form>
        </div>
      </div>
    );
  }

  // The Dashboard Screen
  let dashboardContent;
  if (loading) {
    dashboardContent = (
      <p className="text-center mt-10 text-sand-600">Loading...</p>
    );
  } else if (queries.length === 0) {
    dashboardContent = (
      <div className="text-center mt-20 text-sand-600">
        <span className="text-4xl">🎉</span>
        <p className="mt-2">
          No pending queries. The model is fully optimized.
        </p>
      </div>
    );
  } else {
    dashboardContent = (
      <div className="flex flex-col gap-4">
        {queries.map((q) => (
          <div
            key={q.id}
            className="bg-sand-100 p-4 rounded-xl border border-sand-200 flex flex-col gap-3"
          >
            <div>
              <p className="text-xs text-sand-600 uppercase">User Question:</p>
              <p className="font-medium text-sand-800">"{q.rawQuery}"</p>
            </div>
            <div className="flex gap-2">
              {/* NEW: The Dropdown Selection */}
              <select
                value={mappingInputs[q.id] || ""}
                onChange={(e) => handleSelectChange(q.id, e.target.value)}
                className="flex-grow px-3 py-2 text-sm border border-sand-300 rounded-lg outline-none focus:border-sand-600 bg-white"
              >
                <option value="" disabled>
                  -- Select Intent --
                </option>
                {availableIntents.map((intent) => (
                  <option key={intent} value={intent}>
                    {intent}
                  </option>
                ))}
              </select>

              <button
                onClick={() => handleTrain(q.id)}
                className="bg-emotion-happy text-white px-4 py-2 rounded-lg text-sm font-medium hover:bg-opacity-90 transition"
              >
                Train
              </button>

              {/* NEW: The Discard Button */}
              <button
                onClick={() => handleDelete(q.id)}
                className="bg-red-500 text-white px-4 py-2 rounded-lg text-sm font-medium hover:bg-opacity-90 transition"
                title="Discard this junk query"
              >
                🗑️
              </button>
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <div className="absolute inset-0 bg-white/95 backdrop-blur-xl z-50 flex flex-col rounded-3xl p-6 overflow-y-auto shadow-2xl">
      <div className="flex justify-between items-center mb-6 border-b border-sand-200 pb-4">
        <div>
          <h2 className="text-2xl font-bold text-sand-800">
            AI Training Center
          </h2>
          <p className="text-sm text-emotion-confused">
            Map unknown queries to database intents.
          </p>
        </div>
        <button
          onClick={onClose}
          className="bg-sand-200 text-sand-800 px-4 py-2 rounded-full hover:bg-sand-300 transition"
        >
          Close
        </button>
      </div>

      {dashboardContent}
    </div>
  );
};

AdminPanel.propTypes = {
  onClose: PropTypes.func.isRequired,
};

export default AdminPanel;
