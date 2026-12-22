const boton = document.querySelector("#mostrar-clave");
const contrasena = document.querySelector("#contrasena");

boton.hidden = false;
boton.addEventListener("click", () => {
    const visible = contrasena.type === "password";
    contrasena.type = visible ? "text" : "password";
    boton.textContent = visible ? "Ocultar" : "Mostrar";
});

