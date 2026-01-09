<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Serpientes y Escaleras Éticas</title>

<style>
body {
    margin: 0;
    height: 100vh;
    background: radial-gradient(circle, #1b2735, #090a0f);
    display: flex;
    justify-content: center;
    align-items: center;
    font-family: Arial, sans-serif;
    color: white;
}

.panel {
    background: #111;
    padding: 20px;
    border-radius: 20px;
    width: 620px;
    box-shadow: 0 0 30px rgba(0,255,200,0.4);
    text-align: center;
}

h1 {
    margin-bottom: 5px;
}

.turno {
    font-size: 18px;
    color: #00ffcc;
    margin-bottom: 10px;
}

.tablero {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: 6px;
    margin: 15px 0;
}

.casilla {
    background: #222;
    height: 65px;
    border-radius: 10px;
    position: relative;
    font-size: 13px;
    border: 2px solid #333;
}

.casilla.etica {
    border-color: #2ecc71;
}

.casilla.noetica {
    border-color: #e74c3c;
}

.casilla span {
    position: absolute;
    top: 4px;
    left: 6px;
    font-size: 12px;
}

.jugador {
    position: absolute;
    bottom: 5px;
    right: 5px;
    font-size: 22px;
}

.jugador2 {
    right: 30px;
}

button {
    padding: 10px 18px;
    border: none;
    border-radius: 10px;
    font-size: 16px;
    cursor: pointer;
    background: #f39c12;
    color: black;
    font-weight: bold;
}

button:hover {
    opacity: 0.85;
}

#mensaje {
    margin-top: 10px;
    min-height: 45px;
    font-weight: bold;
}
</style>
</head>

<body>

<div class="panel">
    <h1>🐍🪜 Serpientes y Escaleras Éticas</h1>
    <div class="turno" id="turno">Turno: Jugador 1 🎯</div>

    <div class="tablero" id="tablero"></div>

    <button onclick="tirarDado()">🎲 Tirar dado</button>

    <p id="mensaje"></p>
</div>

<script>
/* CONFIGURACIÓN */
const totalCasillas = 25;

/* POSICIONES */
let jugador1 = 1;
let jugador2 = 1;
let turno = 1;

/* ESCALERAS (ÉTICA) */
const escaleras = {
    3: {to: 11, msg: "Honestidad te hace avanzar"},
    6: {to: 17, msg: "Ayudar a otros tiene recompensa"},
    9: {to: 18, msg: "Responsabilidad reconocida"}
};

/* SERPIENTES (NO ÉTICA) */
const serpientes = {
    14: {to: 4, msg: "Deshonestidad trae consecuencias"},
    19: {to: 8, msg: "Abusar de otros te retrasa"},
    22: {to: 10, msg: "Falta de respeto tiene costo"}
};

/* SONIDOS */
const audioCtx = new (window.AudioContext || window.webkitAudioContext)();

function sonido(freq, dur = 0.3) {
    const osc = audioCtx.createOscillator();
    const gain = audioCtx.createGain();
    osc.connect(gain);
    gain.connect(audioCtx.destination);
    osc.frequency.value = freq;
    gain.gain.setValueAtTime(0.3, audioCtx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.01, audioCtx.currentTime + dur);
    osc.start();
    osc.stop(audioCtx.currentTime + dur);
}

/* CREAR TABLERO */
const tablero = document.getElementById("tablero");

for (let i = 1; i <= totalCasillas; i++) {
    const div = document.createElement("div");
    div.className = "casilla";
    div.id = "c" + i;

    if (escaleras[i]) div.classList.add("etica");
    if (serpientes[i]) div.classList.add("noetica");

    div.innerHTML = `<span>${i}</span>`;
    tablero.appendChild(div);
}

actualizarFichas();

/* JUEGO */
function tirarDado() {
    sonido(500);
    const dado = Math.floor(Math.random() * 6) + 1;

    let pos = turno === 1 ? jugador1 : jugador2;
    pos += dado;
    if (pos > totalCasillas) pos = totalCasillas;

    setTimeout(() => {
        if (escaleras[pos]) {
            sonido(800);
            mensaje("🪜 " + escaleras[pos].msg);
            pos = escaleras[pos].to;
        } else if (serpientes[pos]) {
            sonido(200);
            mensaje("🐍 " + serpientes[pos].msg);
            pos = serpientes[pos].to;
        } else {
            mensaje("Avanzó " + dado + " casillas");
        }

        if (turno === 1) jugador1 = pos;
        else jugador2 = pos;

        actualizarFichas();

        if (pos === totalCasillas) {
            ganar(turno);
            return;
        }

        turno = turno === 1 ? 2 : 1;
        document.getElementById("turno").textContent =
            "Turno: Jugador " + turno + (turno === 1 ? " 🎯" : " 🚀");
    }, 300);
}

function actualizarFichas() {
    document.querySelectorAll(".jugador").forEach(j => j.remove());

    const f1 = document.createElement("div");
    f1.className = "jugador";
    f1.textContent = "🎯";
    document.getElementById("c" + jugador1).appendChild(f1);

    const f2 = document.createElement("div");
    f2.className = "jugador jugador2";
    f2.textContent = "🚀";
    document.getElementById("c" + jugador2).appendChild(f2);
}

function mensaje(txt) {
    document.getElementById("mensaje").textContent = txt;
}

function ganar(jugador) {
    sonido(1000, 0.6);
    setTimeout(() => {
        alert("🏆 Jugador " + jugador + " ganó demostrando ética");
        location.reload();
    }, 300);
}
</script>

</body>
</html>
