import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import "./index.css";
import { BrowserRouter, Navigate, Route, Routes } from "react-router";

import { Login } from "./pages/Login/Login.jsx";
import { Main } from "./pages/Main/Main.jsx";

createRoot(document.getElementById("root")).render(
  <StrictMode>
    <BrowserRouter>
      <Routes>

        
        <Route path="/" element={<Login />} />
        <Route path="/login" element={<Navigate to="/" replace />} />
        <Route path="/main" element={<Main />} />
        <Route path="/planeacion" element={<Main />} />
        <Route path="/planeacion/programas" element={<Main />} />
        <Route path="/planeacion/programas/ficha/:idPrograma" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/minutas" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/menus" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/modalidades-grupos" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/calendario" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/rutas" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/despachos/generar" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/menus/:menuId/preparaciones" element={<Main />} />
        <Route path="/planeacion/programas/:programaId/coberturas" element={<Main />} />
        <Route path="/planeacion/programas/:programaId/coberturas/sedes/:sedeId" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/preparaciones" element={<Main />} />
        <Route path="/planeacion/programas/:idPrograma/preparaciones/:idModalidad/:idPreparacion" element={<Main />} />
        <Route path="/planeacion/programas/instituciones-sedes" element={<Main />} />
        <Route path="/planeacion/departamentos" element={<Main />} />
        <Route path="/planeacion/municipios" element={<Main />} />
        <Route path="/planeacion/instituciones-educativas" element={<Main />} />
        <Route path="/planeacion/sedes-educativas" element={<Main />} />
        <Route path="/planeacion/modalidades-alimentarias" element={<Main />} />
        <Route path="/planeacion/grupos-beneficiarios" element={<Main />} />
        <Route path="/planeacion/unidades-medida" element={<Main />} />
        <Route path="/planeacion/preparaciones" element={<Main />} />
        <Route path="/planeacion/ingredientes" element={<Navigate to="/planeacion" replace />} />
      </Routes>
    </BrowserRouter>
  </StrictMode>
);
