document.getElementById("btn").onclick = async () => {
    const res = await fetch("http://localhost:8080/ping");
    document.getElementById("out").innerText = await res.text();
};
