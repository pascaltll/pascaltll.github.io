(() => {
  const container = document.getElementById("ascii-bg");
  if (!container) return;

  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    container.textContent = "";
    return;
  }

  // De menos a más densidad para que las corrientes de luz resalten
  const ramp = " .:-=+*#%@";
  let cols = 128;
  let rows = 46;
  let time = 0;
  let lastTime = 0;
  const fpsInterval = 1000 / 26;

  function resizeGrid() {
    const sample = document.createElement("span");
    sample.textContent = "M";
    sample.style.visibility = "hidden";
    sample.style.position = "absolute";
    container.appendChild(sample);

    const rect = sample.getBoundingClientRect();
    const charW = rect.width || 8;
    const charH = rect.height || 13;
    container.removeChild(sample);

    const width = container.clientWidth || window.innerWidth || 960;
    const height = container.clientHeight || window.innerHeight || 720;

    cols = Math.max(50, Math.min(185, Math.floor(width / charW)));
    rows = Math.max(24, Math.min(90, Math.floor(height / charH)));
  }

  function renderFrame(now) {
    if (now - lastTime < fpsInterval) {
      requestAnimationFrame(renderFrame);
      return;
    }
    lastTime = now;
    time += 0.045;

    const aspect = 1.88;
    // Ligero desplazamiento para dar sensación de encuadre con ángulo
    const cx = cols * 0.52;
    const cy = rows * 0.5;

    // Ángulo de cámara inclinado (~24° de giro en el plano)
    const tiltAngle = 0.42;
    const cosT = Math.cos(tiltAngle);
    const sinT = Math.sin(tiltAngle);

    const horizonRadius = Math.min(cols, rows * aspect) * 0.165;
    const diskInner = horizonRadius * 1.16;
    const diskOuter = horizonRadius * 3.55;
    const midR = (diskInner + diskOuter) * 0.5;
    const halfSpan = (diskOuter - diskInner) * 0.5;

    const lines = new Array(rows);

    for (let y = 0; y < rows; y++) {
      let line = "";
      const rawDy = (y - cy) * aspect;

      for (let x = 0; x < cols; x++) {
        const rawDx = x - cx;

        // Rotación del sistema para ángulo diagonal/inclinado
        const rx = rawDx * cosT - rawDy * sinT;
        const ry = rawDx * sinT + rawDy * cosT;

        // Compresión vertical del disco de acreción en perspectiva
        const diskY = ry * 2.65;
        const rDisk = Math.hypot(rx, diskY);
        const thetaDisk = Math.atan2(diskY, rx);

        // Distancia al centro del agujero negro (con ligera elipse)
        const directDist = Math.hypot(rx * 0.96, ry * 1.08);

        // Sombra central del horizonte de sucesos
        if (directDist < horizonRadius * 0.84) {
          line += " ";
          continue;
        }

        let intensity = 0;

        // 1) Flujo de luz recorriendo el disco de acreción
        if (rDisk >= diskInner && rDisk <= diskOuter) {
          // Velocidad angular mayor cerca del horizonte (efecto kepleriano/relativista)
          const radialNorm = Math.max(0.15, (rDisk - diskInner) / (diskOuter - diskInner));
          const angularSpeed = 2.6 / Math.pow(radialNorm + 0.35, 0.85);

          // Ondas/estelas de luz que viajan a lo largo del ángulo orbital
          const streamA = 0.5 + 0.5 * Math.cos(thetaDisk * 2 - time * angularSpeed + rDisk * 0.22);
          const streamB = 0.5 + 0.5 * Math.sin(thetaDisk * 4 - time * (angularSpeed * 1.35) - rDisk * 0.45);
          const lightPulse = Math.pow(0.55 * streamA + 0.45 * streamB, 1.35);

          const falloff = Math.pow(Math.max(0, 1 - Math.abs(rDisk - midR) / halfSpan), 0.8);
          // Brillo asimétrico (lado de acercamiento más luminoso)
          const beaming = 0.62 + 0.38 * Math.cos(thetaDisk - 0.55);

          intensity = Math.max(intensity, falloff * (0.28 + 0.88 * lightPulse) * beaming);
        }

        // 2) Anillo de fotones y flujo curvo alrededor del horizonte
        const photonDist = Math.abs(directDist - horizonRadius * 1.02);
        const ringBand = Math.max(2.2, horizonRadius * 0.22);
        if (photonDist < ringBand) {
          const thetaRing = Math.atan2(ry, rx);
          const ringFlow = 0.65 + 0.35 * Math.sin(thetaRing * 3 - time * 4.2);
          const ringProfile = Math.pow(1 - photonDist / ringBand, 1.35);
          intensity = Math.max(intensity, ringProfile * ringFlow * 0.98);
        }

        // 3) Arco de lente gravitacional superior/inferior con luz recorriéndolo
        const lensDist = Math.hypot(rx * 0.9, ry * 1.42);
        const lensGap = Math.abs(lensDist - horizonRadius * 1.52);
        if (lensGap < ringBand * 1.25) {
          const thetaLens = Math.atan2(ry * 1.42, rx * 0.9);
          const lensFlow = 0.5 + 0.5 * Math.cos(thetaLens * 2 - time * 3.1);
          const lensProfile = 1 - lensGap / (ringBand * 1.25);
          intensity = Math.max(intensity, lensProfile * (0.3 + 0.55 * lensFlow));
        }

        if (intensity <= 0.05) {
          line += " ";
        } else {
          const clamped = Math.min(1, intensity);
          const idx = Math.min(ramp.length - 1, Math.floor(clamped * (ramp.length - 1)));
          line += ramp[idx];
        }
      }
      lines[y] = line;
    }

    container.textContent = lines.join("\n");
    requestAnimationFrame(renderFrame);
  }

  resizeGrid();
  window.addEventListener("resize", resizeGrid);
  requestAnimationFrame(renderFrame);
})();
