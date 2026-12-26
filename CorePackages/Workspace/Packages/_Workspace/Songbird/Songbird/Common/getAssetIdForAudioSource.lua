local function getAssetIdForAudioSource(instance): number?
	local v
	if instance:IsA("Sound") then
		v = instance.SoundId
	elseif instance:IsA("AudioPlayer") then
		v = instance.Asset
	end

	local match = v:match("rbxassetid://(.+)")

	return tonumber(match)
end

return getAssetIdForAudioSource