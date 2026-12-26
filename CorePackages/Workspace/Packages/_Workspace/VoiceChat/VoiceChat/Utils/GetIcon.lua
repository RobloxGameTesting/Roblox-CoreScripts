function getIconSrc(p: string, p2: string): string
	local text = p2 and p2 .. "/" or ""
	return "rbxasset://textures/ui/VoiceChat/" .. text .. p .. ".png"
end

return function(kind: string, p: string, p2: number?)
	if kind == "Unmuted" then
		local v = math.floor(0.5 + 5 * (p2 or math.random())) * 20
		return p2 and getIconSrc("Unmuted" .. tostring(v), p) or getIconSrc("Blank", p)
	end
	return getIconSrc(kind, p)
end