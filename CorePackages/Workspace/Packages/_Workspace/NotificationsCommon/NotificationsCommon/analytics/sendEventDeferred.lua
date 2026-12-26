local EventIngestService = game:GetService("EventIngestService")
local parent = script.Parent.Parent.Parent
local getPlatformTarget = require(parent.Analytics).getPlatformTarget

return function(p: string, p2: string, options)
	EventIngestService:SendEventDeferred(
		getPlatformTarget(),
		p,
		p2,
		options or {}
	)
end