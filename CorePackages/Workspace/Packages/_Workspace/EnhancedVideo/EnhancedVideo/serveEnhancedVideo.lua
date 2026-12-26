local parent = script.Parent
local parent2 = parent.Parent

local Url = require(parent2.Http).Url

local function serveEnhancedVideo(callback, p: number)
	local text = `{Url.APIS_URL}enhanced-video-experience-service/v1/serve-enhanced-video?universeId={p}`
	return callback(text, "GET")
end

return serveEnhancedVideo