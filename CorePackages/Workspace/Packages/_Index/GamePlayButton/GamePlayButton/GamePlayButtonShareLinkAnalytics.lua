local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError

local strictInterface = t.strictInterface({
	placeId = t.string,
	playButtonState = t.string,
	universeId = t.string,
})

return function(p, p2)
	local success, result = strictInterface(p2)
	if not success then
		mutedError(result)
	end

	p.EventStream:setRBXEventStream("GamePlayButton", "shareLinkGameJoin", p2)

	p.Diag:reportCounter("shareLinkGameJoin", 1)
end