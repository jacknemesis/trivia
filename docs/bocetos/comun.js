// Dibujos compartidos de los bocetos: plantas del huerto en SVG.
// Estados: semilla, brote, hoja, fruto, sediento, cerrado.
const C = {
  tierra: '#6B4A33', tierraOsc: '#4E3424', hoja: '#4E8A3A', hojaClara: '#7FAE5C',
  trigo: '#D9A441', granada: '#B52B57', seca: '#B7A35E', agua: '#3D7FB8', tronco: '#7A5634',
};

function suelo() {
  return `<ellipse cx="50" cy="86" rx="40" ry="9" fill="${C.tierraOsc}"/>
          <ellipse cx="50" cy="84" rx="38" ry="7.5" fill="${C.tierra}"/>
          <path d="M24 84 q6 -2 12 0 M44 86 q6 -2 12 0 M62 83 q6 -2 12 0" stroke="${C.tierraOsc}" stroke-width="1.4" fill="none" stroke-linecap="round"/>`;
}
function hojaPath(x, y, ang, largo, color) {
  return `<path d="M0 0 C ${largo * .35} ${-largo * .32}, ${largo * .8} ${-largo * .22}, ${largo} 0 C ${largo * .8} ${largo * .22}, ${largo * .35} ${largo * .3}, 0 0 Z"
           transform="translate(${x} ${y}) rotate(${ang})" fill="${color}"/>`;
}
function planta(estado) {
  let s = suelo();
  if (estado === 'semilla' || estado === 'cerrado') {
    const op = estado === 'cerrado' ? .35 : 1;
    s += `<g opacity="${op}"><ellipse cx="50" cy="79" rx="9" ry="6" fill="${C.trigo}"/>
          <path d="M45 78 q5 -4 10 0" stroke="#9C6F1E" stroke-width="1.3" fill="none"/></g>`;
    if (estado === 'cerrado') s += `<circle cx="50" cy="79" r="13" fill="none" stroke="${C.tierraOsc}" stroke-width="1.4" stroke-dasharray="3 3" opacity=".5"/>`;
    return s;
  }
  if (estado === 'brote') {
    s += `<path d="M50 82 C 50 74, 49 68, 50 60" stroke="${C.hoja}" stroke-width="3" fill="none" stroke-linecap="round"/>`
      + hojaPath(50, 62, -150, 15, C.hojaClara) + hojaPath(50, 62, -30, 15, C.hoja);
    return s;
  }
  if (estado === 'hoja' || estado === 'sediento') {
    const col = estado === 'sediento' ? C.seca : C.hoja;
    const col2 = estado === 'sediento' ? '#CDBB78' : C.hojaClara;
    const caida = estado === 'sediento' ? 38 : 0;
    s += `<path d="M50 82 C 50 66, ${estado === 'sediento' ? 54 : 49} 50, ${estado === 'sediento' ? 58 : 50} 36" stroke="${col}" stroke-width="3.2" fill="none" stroke-linecap="round"/>`
      + hojaPath(50, 70, -160 + caida, 16, col2) + hojaPath(50, 66, -20 + caida, 17, col)
      + hojaPath(51, 54, -150 + caida, 15, col) + hojaPath(52, 50, -30 + caida, 15, col2)
      + hojaPath(estado === 'sediento' ? 57 : 50, 38, -100 + caida, 13, col);
    if (estado === 'sediento') s += `<path d="M80 26 C 80 26, 73 35, 73 39 a7 7 0 0 0 14 0 C 87 35, 80 26, 80 26 Z" fill="${C.agua}"/>`;
    return s;
  }
  if (estado === 'fruto') {
    s += `<path d="M50 83 C 49 72, 51 62, 50 52" stroke="${C.tronco}" stroke-width="6" fill="none" stroke-linecap="round"/>
          <circle cx="50" cy="36" r="22" fill="${C.hoja}"/><circle cx="35" cy="44" r="13" fill="${C.hoja}"/>
          <circle cx="66" cy="44" r="13" fill="${C.hoja}"/><circle cx="44" cy="28" r="12" fill="${C.hojaClara}" opacity=".7"/>`;
    for (const [x, y] of [[40, 42], [60, 34], [54, 50]]) {
      s += `<circle cx="${x}" cy="${y}" r="6" fill="${C.granada}"/><path d="M${x - 2} ${y - 6} l1 -2 l1 2 l1 -2 l1 2" stroke="#7E1B3B" stroke-width="1" fill="none"/>`;
    }
    return s;
  }
  return s;
}
function svgPlanta(estado, tam) {
  return `<svg viewBox="0 0 100 100" width="${tam}" height="${tam}" aria-hidden="true">${planta(estado)}</svg>`;
}
document.querySelectorAll('[data-planta]').forEach(el => {
  el.innerHTML = svgPlanta(el.dataset.planta, +(el.dataset.tam || 64));
});
