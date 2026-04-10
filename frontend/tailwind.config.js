/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      colors: {
        sand: {
          100: "#F7F5F0",
          200: "#EBE5D9",
          300: "#D8CEBE",
          600: "#8C7B65",
          800: "#4A4135",
        },
        emotion: {
          happy: "#6B8E23",
          confused: "#D4A373",
          thinking: "#728FCE",
        },
      },
      fontFamily: {
        sans: ["Outfit", "sans-serif"],
      },
      keyframes: {
        gentleShake: {
          "0%, 100%": { transform: "translateX(0)" },
          "25%": { transform: "translateX(-3px) rotate(-5deg)" },
          "75%": { transform: "translateX(3px) rotate(5deg)" },
        },
      },
      animation: {
        gentleShake: "gentleShake 0.5s ease-in-out",
      },
    },
  },
  plugins: [],
};
