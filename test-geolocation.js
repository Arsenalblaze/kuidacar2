// Teste da funcionalidade de geolocalização
async function testGeolocation() {
  console.log("🧪 Testando geolocalização...");

  if (!navigator.geolocation) {
    console.error("❌ Geolocalização não suportada");
    return;
  }

  try {
    const position = await new Promise((resolve, reject) => {
      navigator.geolocation.getCurrentPosition(resolve, reject, {
        enableHighAccuracy: true,
        timeout: 10000,
        maximumAge: 300000
      });
    });

    const { latitude, longitude } = position.coords;
    console.log("✅ Localização obtida:", { latitude, longitude });

    // Testar geocoding
    const response = await fetch(
      `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=AIzaSyCofHr8WdkuUuJnS-HVNyWC8q6lQ8zB5uw&language=pt-BR`
    );

    const data = await response.json();
    console.log("📍 Geocoding result:", data);

    if (data.status === "OK" && data.results.length > 0) {
      console.log("✅ Endereço obtido:", data.results[0].formatted_address);
    } else {
      console.log("⚠️ Geocoding falhou, usando coordenadas");
    }

  } catch (error) {
    console.error("❌ Erro na geolocalização:", error);
  }
}

// Executar teste se estiver no navegador
if (typeof window !== 'undefined') {
  testGeolocation();
}