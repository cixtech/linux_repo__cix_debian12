table.insert(alsa_monitor.rules, {
  matches = {
	  {
		  { "device.profile.name", "matches", "HiFi: hw:cixsky1,*" },
	  }
  },
  apply_properties = {
    ["audio.allowed-rates"] = "48000",
  },
})

