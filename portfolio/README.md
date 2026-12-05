# Animated React Portfolio

A premium, high-impact personal portfolio website built with React, Vite, and modern animation libraries.

## 🚀 Tech Stack

- **Framework:** [React 19](https://react.dev/)
- **Build Tool:** [Vite](https://vitejs.dev/)
- **Animations:** [GSAP](https://greensock.com/gsap/) & [Framer Motion](https://www.framer.com/motion/)
- **Styling:** Vanilla CSS (Modern CSS features)

## 🛠️ Getting Started

Follow these instructions to get a copy of the project up and running on your local machine.

### Prerequisites

Make sure you have **Node.js** (v18.0.0 or higher) and **npm** installed on your system.

### Installation

1. **Clone the repository:**
   ```bash
   git clone <your-repo-url>
   cd portfolio
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Start the development server:**
   ```bash
   npm run dev
   ```
   The site will be available at `http://localhost:5173`.

## 📜 Available Scripts

In the project directory, you can run:

| Script | Description |
| :--- | :--- |
| `npm run dev` | Runs the app in the development mode with HMR. |
| `npm run build` | Builds the app for production to the `dist` folder. |
| `npm run preview` | Locally previews the production build. |
| `npm run lint` | Runs ESLint to find and fix problems in the codebase. |

## 📁 Project Structure

- `src/App.jsx`: Portfolio sections (`Navigation`, `Hero`, `About`, `Work`, `SideQuests`, `Contact`).
- `src/SceneBackground.jsx`: Fixed celestial backdrop and scroll-driven layer reveals.
- `src/data/projects.js`: Project archive entries.
- `src/Portfolio.css` & `src/index.css`: Theme tokens, responsive styles, and base reset.
- `scripts/prepare-hero-layers.ps1`: Extracts `moon.png` and `cat.png` layers from `dist/hero_new.png`.

---

Built with ❤️ using React & Vite.
