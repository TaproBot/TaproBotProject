import { useState, useEffect, useRef } from "react";
import PropTypes from "prop-types";

const apiUrl = import.meta.env.VITE_BACKEND_BASE_URL;

/**
 * Custom Searchable Dropdown Component.
 * Replaces the native select element to allow administrators to filter through
 * hundreds of potential intent parameters rapidly.
 * * @component
 * @param {Object} props - The component properties.
 * @param {string} props.value - The currently selected intent value.
 * @param {Function} props.onChange - Callback triggered when a new option is selected.
 * @param {Array<string>} props.options - The complete list of available intent strings.
 * @param {string} props.placeholder - The default text displayed when no selection is made.
 * @returns {JSX.Element} The rendered searchable dropdown UI.
 */
const SearchableDropdown = ({ value, onChange, options, placeholder }) => {
  const [isOpen, setIsOpen] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");
  const dropdownRef = useRef(null);

  /**
   * Side-Effect: Manages the 'click outside' behavior to close the dropdown gracefully.
   * Attaches an event listener to the document and cleans it up on unmount.
   */
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsOpen(false);
      }
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, []);

  // Compute the filtered list dynamically based on the current search input
  const filteredOptions = options.filter((opt) =>
    opt.toLowerCase().includes(searchTerm.toLowerCase()),
  );

  return (
    <div className="relative flex-grow min-w-[180px]" ref={dropdownRef}>
      {/* Dropdown Trigger Button */}
      <button
        type="button"
        onClick={() => setIsOpen(!isOpen)}
        className="w-full text-left px-3 py-2 text-xs border border-sand-300 rounded-lg outline-none bg-white font-medium text-sand-800 flex justify-between items-center hover:border-sand-600 transition-colors shadow-sm"
      >
        <span className="truncate">{value || placeholder}</span>
        <span className="ml-2 text-sand-500 text-[10px]">▼</span>
      </button>

      {/* Expandable Menu Overlay */}
      {isOpen && (
        <div className="absolute z-50 w-full mt-1 bg-white border border-sand-200 rounded-xl shadow-xl overflow-hidden animate-[fadeIn_0.15s_ease-out]">
          <div className="p-2 bg-sand-50 border-b border-sand-200">
            <input
              type="text"
              className="w-full px-3 py-1.5 text-xs border border-sand-300 rounded-md outline-none focus:border-sand-800 focus:ring-1 focus:ring-sand-800 transition-all bg-white"
              placeholder="Search intents..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              autoFocus
            />
          </div>
          <ul className="max-h-40 overflow-y-auto scrollbar-thin scrollbar-thumb-sand-300">
            {filteredOptions.length > 0 ? (
              filteredOptions.map((opt) => (
                <li
                  key={opt}
                  className="border-b border-sand-100 last:border-b-0"
                >
                  <button
                    type="button"
                    onClick={() => {
                      onChange(opt);
                      setIsOpen(false);
                      setSearchTerm(""); // Reset search after selection
                    }}
                    className="w-full text-left px-3 py-2 text-xs text-sand-800 hover:bg-sand-100 cursor-pointer transition-colors focus:outline-none focus:bg-sand-100"
                  >
                    {opt}
                  </button>
                </li>
              ))
            ) : (
              <li className="px-3 py-3 text-xs text-sand-500 text-center italic">
                No matching intents found.
              </li>
            )}
          </ul>
        </div>
      )}
    </div>
  );
};

SearchableDropdown.propTypes = {
  value: PropTypes.string,
  onChange: PropTypes.func.isRequired,
  options: PropTypes.arrayOf(PropTypes.string).isRequired,
  placeholder: PropTypes.string,
};

/**
 * Administrative Control Center interface.
 * Implements a secure Human-In-The-Loop (HITL) dashboard mapping unclassified user strings
 * securely to backend MySQL validation layers and OpenNLP training commands.
 * * @component
 * @param {Object} props - The component properties.
 * @param {Function} props.onClose - Callback function triggered to unmount the modal.
 * @returns {JSX.Element} The rendered admin modal dashboard.
 */
const AdminPanel = ({ onClose }) => {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [passcode, setPasscode] = useState("");
  const [queries, setQueries] = useState([]);
  const [availableIntents, setAvailableIntents] = useState([]);
  const [loading, setLoading] = useState(false);
  const [mappingInputs, setMappingInputs] = useState({});

  /**
   * Validates the session identity using environment-secured clearance keys.
   * * @param {Event} e - The DOM synthetic event triggered by the login form.
   */
  const handleLogin = (e) => {
    e.preventDefault();
    if (passcode === import.meta.env.VITE_ADMIN_PASSCODE) {
      setIsAuthenticated(true);
    } else {
      alert("Invalid administrative clearance passcode.");
      setPasscode("");
    }
  };

  /**
   * Side-Effect: Executes initialization routines immediately upon successful authentication.
   * Triggers parallel fetching of both pending queries and valid routing domains.
   */
  useEffect(() => {
    if (isAuthenticated) {
      fetchDashboardData();
    }
  }, [isAuthenticated]);

  /**
   * Aggregates necessary operational parameters from the Spring Boot API.
   * * @async
   */
  const fetchDashboardData = async () => {
    setLoading(true);
    try {
      const [queriesRes, intentsRes] = await Promise.all([
        fetch(`${apiUrl}/admin/unrecognized`),
        fetch(`${apiUrl}/admin/intents`),
      ]);

      if (!queriesRes.ok || !intentsRes.ok)
        throw new Error("Synchronization stream parsing fault");

      const queriesData = await queriesRes.json();
      const intentsData = await intentsRes.json();

      setQueries(queriesData);
      setAvailableIntents(intentsData);
    } catch (error) {
      console.error("Dashboard initialization failure:", error);
    } finally {
      setLoading(false);
    }
  };

  /**
   * Updates controlled local state mapping custom Dropdown selections to specific target IDs.
   * * @param {number} id - The unique primary key of the UnrecognizedQuery entity.
   * @param {string} value - The selected target intent keyword string.
   */
  const handleSelectChange = (id, value) => {
    setMappingInputs((prev) => ({ ...prev, [id]: value }));
  };

  /**
   * Triggers a hard deletion purge command back to the persistence layer.
   * * @async
   * @param {number} id - The ID of the isolated query sequence to discard.
   */
  const handleDelete = async (id) => {
    if (
      !globalThis.confirm(
        "Confirm deletion of isolated noise query sequence from logging engine?",
      )
    )
      return;

    try {
      const res = await fetch(`${apiUrl}/admin/unrecognized/${id}`, {
        method: "DELETE",
      });
      if (!res.ok) throw new Error("Transaction state execution timeout");
      setQueries((prev) => prev.filter((q) => q.id !== id));
    } catch (error) {
      console.error("Purge command dispatch failed:", error);
    }
  };

  /**
   * Dispatches validation mappings to the Spring Boot endpoint, triggering
   * disk updates and dynamic NLP in-memory re-compilation.
   * * @async
   * @param {number} id - The source ID mapping the unclassified execution sequence.
   */
  const handleTrain = async (id) => {
    const intentKeyword = mappingInputs[id];
    if (!intentKeyword)
      return alert("Select a base intent parameter to target mapping.");

    try {
      const response = await fetch(`${apiUrl}/admin/train`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ queryId: id, intentKeyword: intentKeyword }),
      });

      if (response.status === 409) {
        alert(
          "Verification Warning: NLP categorizer matrices already map identical lexical sequences.",
        );
        return;
      }

      if (!response.ok) throw new Error("Model parameter payload rejection");

      setQueries((prev) => prev.filter((q) => q.id !== id));
      setMappingInputs((prev) => {
        const newState = { ...prev };
        delete newState[id];
        return newState;
      });
    } catch (error) {
      console.error("Active execution sequence training failed:", error);
      alert("Engine interface exception execution fault encountered.");
    }
  };

  if (!isAuthenticated) {
    return (
      <div className="absolute inset-0 bg-sand-900/90 backdrop-blur-md z-50 flex items-center justify-center p-4 animate-[fadeIn_0.2s_ease-out]">
        <div className="bg-white p-6 sm:p-8 rounded-3xl shadow-2xl w-full max-w-sm relative border border-white/20">
          <button
            onClick={onClose}
            className="absolute top-4 right-4 w-8 h-8 rounded-full bg-sand-100 flex items-center justify-center text-sand-600 hover:bg-sand-200 hover:text-sand-900 transition-colors"
          >
            ✕
          </button>
          <div className="text-center mb-6">
            <span className="text-3xl">🔒</span>
            <h2 className="text-xl font-bold text-sand-900 mt-2 tracking-tight">
              Administrative Authentication
            </h2>
            <p className="text-xs text-sand-600 mt-1">
              Provide core framework operator validation credentials.
            </p>
          </div>
          <form onSubmit={handleLogin} className="flex flex-col gap-3.5">
            <input
              type="password"
              placeholder="••••"
              value={passcode}
              onChange={(e) => setPasscode(e.target.value)}
              className="px-4 py-3 border border-sand-300 rounded-xl text-center tracking-[0.5em] text-lg outline-none focus:border-sand-800 focus:ring-2 focus:ring-sand-200 font-bold transition-all"
              autoFocus
            />
            <button
              type="submit"
              className="bg-sand-800 text-white py-3 rounded-xl font-bold hover:bg-sand-700 active:scale-95 transition-all duration-200 shadow-md"
            >
              Verify Session Identity
            </button>
          </form>
        </div>
      </div>
    );
  }

  const getOperationalLogsUi = () => {
    return (
      <div className="flex flex-col gap-3.5 pb-20">
        {" "}
        {/* Added pb-20 to allow dropdown overlay space */}
        {queries.map((q) => (
          <div
            key={q.id}
            className="bg-sand-50/80 p-4 rounded-2xl border border-sand-200/80 flex flex-col gap-3 shadow-xs transition-all hover:border-sand-300"
          >
            <div>
              <span className="text-[10px] font-bold text-sand-500 uppercase tracking-wider block">
                Raw Execution Input Sequence:
              </span>
              <p className="font-semibold text-sand-900 text-xs sm:text-sm mt-0.5 leading-snug">
                "{q.rawQuery}"
              </p>
            </div>
            <div className="flex flex-wrap sm:flex-nowrap items-start gap-2 pt-1.5 border-t border-sand-200/60 relative">
              {/* Refactored Searchable Dropdown Implementation */}
              <SearchableDropdown
                value={mappingInputs[q.id]}
                onChange={(value) => handleSelectChange(q.id, value)}
                options={availableIntents}
                placeholder="-- Select Target Parameter --"
              />

              <div className="flex gap-1.5 shrink-0 ml-auto">
                <button
                  onClick={() => handleTrain(q.id)}
                  className="bg-sand-800 hover:bg-sand-900 text-white px-3.5 py-2 rounded-lg text-xs font-bold transition-colors shadow-xs active:scale-95"
                >
                  Compile
                </button>
                <button
                  onClick={() => handleDelete(q.id)}
                  className="bg-red-50 hover:bg-red-100 text-red-600 border border-red-200 p-2 rounded-lg text-xs font-bold transition-colors active:scale-95"
                  title="Discard input parameter completely"
                >
                  <svg
                    xmlns="http://www.w3.org/2000/svg"
                    viewBox="0 0 20 20"
                    fill="currentColor"
                    className="w-4 h-4"
                  >
                    <path
                      fillRule="evenodd"
                      d="M8.75 1A2.75 2.75 0 0 0 6 3.75v.443c-.795.077-1.584.176-2.365.298a.75.75 0 1 0 .23 1.482l.149-.022.841 10.518A2.75 2.75 0 0 0 7.596 19h4.807a2.75 2.75 0 0 0 2.742-2.53l.841-10.52.149.023a.75.75 0 0 0 .23-1.482A41.03 41.03 0 0 0 14 4.193V3.75A2.75 2.75 0 0 0 11.25 1h-2.5ZM10 4c.84 0 1.673.025 2.5.075V3.75c0-.69-.56-1.25-1.25-1.25h-2.5c-.69 0-1.25.56-1.25 1.25v.325C8.327 4.025 9.16 4 10 4ZM8.58 7.72a.75.75 0 0 0-1.5.06l.3 7.5a.75.75 0 1 0 1.5-.06l-.3-7.5Zm4.34.06a.75.75 0 1 0-1.5-.06l-.3 7.5a.75.75 0 1 0 1.5.06l.3-7.5Z"
                      clipRule="evenodd"
                    />
                  </svg>
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    );
  };

  const getEmptyOperationalLogsUi = () => {
    return (
      <div className="flex flex-col items-center justify-center h-full text-center p-6">
        <span className="text-4xl sm:text-5xl">✨</span>
        <h3 className="text-base font-bold text-sand-800 mt-3">
          NLP Matrix Optimized
        </h3>
        <p className="text-xs text-sand-600 mt-1 max-w-xs">
          Zero pending evaluation frames logged. Categorizer inference routing
          operates at maximum operational capacity.
        </p>
      </div>
    );
  };

  let panelContent;
  if (loading) {
    panelContent = (
      <div className="flex flex-col items-center justify-center h-full gap-3">
        <div className="w-8 h-8 border-4 border-sand-200 border-t-sand-800 rounded-full animate-spin" />
        <p className="text-xs font-semibold text-sand-600">
          Retrieving operational logs...
        </p>
      </div>
    );
  } else if (queries.length === 0) {
    panelContent = getEmptyOperationalLogsUi();
  } else {
    panelContent = getOperationalLogsUi();
  }

  return (
    <div className="absolute inset-0 bg-white/95 backdrop-blur-xl z-50 flex flex-col rounded-3xl p-5 sm:p-6 overflow-hidden shadow-2xl animate-[fadeIn_0.25s_ease-out] border border-sand-200">
      <div className="flex justify-between items-center mb-4 sm:mb-5 pb-4 border-b border-sand-200 shrink-0">
        <div>
          <h2 className="text-lg sm:text-xl font-bold text-sand-900 tracking-tight">
            Active NLP Pipeline Center
          </h2>
          <p className="text-xs text-sand-600 mt-0.5">
            Map unclassified user string nodes directly back to core logic
            triggers.
          </p>
        </div>
        <button
          onClick={onClose}
          className="bg-sand-100 text-sand-700 hover:bg-sand-800 hover:text-white px-3.5 py-2 rounded-xl text-xs font-bold transition-all border border-sand-200 shrink-0 active:scale-95 shadow-sm"
        >
          Close Panel
        </button>
      </div>

      <div className="flex-grow overflow-y-auto pr-1 scrollbar-thin scrollbar-thumb-sand-300">
        {panelContent}
      </div>
    </div>
  );
};

/**
 * Prop validation boundary mapping strict interface structures for React testing constraints.
 */
AdminPanel.propTypes = {
  /** Callback execution triggered to close the overlay */
  onClose: PropTypes.func.isRequired,
};

export default AdminPanel;
