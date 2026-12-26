local patterns = {
	"^roblox://placeid=",
	"^robloxmobile://placeid=",
	"^roblox://experiences/start%?",
	"^robloxmobile://experiences/start%?",
}
local list = { "roblox.com", "robloxlabs.com" }

local function isRobloxWebHost(text: string): boolean
	for _, item in list do
		if text == item or string.sub(text, -(#item + 1)) == "." .. item then
			return true
		end
	end
	return false
end

local function isGameLaunchUrl(text: string)
	for _, pattern in patterns do
		if string.find(text, pattern) then
			return true
		end
	end
	local text2 = string.match(text, "^https?://([^/]+)/games/start%?")
	return text2 ~= nil and isRobloxWebHost(text2)
end

local function getGameLaunchPlaceId(text: string): number?
	local text2 = string.lower(text)
	if not isGameLaunchUrl(text2) then
		return nil
	end
	local result = string.match(text2, "[/?&]placeid=(%d+)")
	return if result then tonumber(result) else nil
end

return getGameLaunchPlaceId