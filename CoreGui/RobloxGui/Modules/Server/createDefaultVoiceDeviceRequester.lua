local function createDefaultVoiceDeviceRequester(data)
	local set = {}
	local set2 = {}

	local function tryCreateDevice(p)
		local success, result = pcall(data.isVoiceEnabledAsync, p)
		if not success then
			data.log("Error getting voice enabled status for", p.Name, ': "', result, '"')
			return
		end
		data.log("Voice enabled for", p.Name, ":", result)
		if result and data.isPlayerInGame(p) then
			xpcall(data.createDevice, function(err)
				data.log("Error creating voice device for", p.Name, ': "', err, '"')
			end, p)
		end
	end

	return function(p)
		if set[p] then
			set2[p] = true
			return
		end
		if data.playerHasDevice(p) then
			data.log("Skipping voice device for", p.Name, "that already has one")
			return
		end

		set[p] = true
		repeat
			set2[p] = nil
			tryCreateDevice(p)
		until not set2[p] or data.playerHasDevice(p) or not data.isPlayerInGame(p)
		set[p] = nil
		set2[p] = nil
	end
end

return createDefaultVoiceDeviceRequester