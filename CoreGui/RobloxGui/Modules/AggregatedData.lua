local AggregatedData = {}
AggregatedData.__index = AggregatedData
function AggregatedData.new()
	local self = {}
	setmetatable(self, AggregatedData)
	return self
end

local function isRbxAssetId(text: string) -- 1 equivalent call inferred from this helper
	return text:find("rbxassetid://")
end

function AggregatedData:addPlay(text: string, playtime: number, loopcount: number)
	if not isRbxAssetId(text) then -- inferred equivalent call
		return
	end

	text = text:sub(14)

	if self[text] == nil then
		self[text] = { playtime = playtime, loopcount = loopcount }
	else
		self[text].playtime += playtime
		self[text].loopcount += loopcount
	end
end

return AggregatedData