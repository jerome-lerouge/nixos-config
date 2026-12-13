# Son avec PipeWire (remplace PulseAudio, compatible avec ses applications).
{
  services.pulseaudio.enable = false;
  # Priorité temps réel pour l'audio, demandée par PipeWire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # applications 32 bits (jeux)
    pulse.enable = true; # compatibilité PulseAudio
  };
}
