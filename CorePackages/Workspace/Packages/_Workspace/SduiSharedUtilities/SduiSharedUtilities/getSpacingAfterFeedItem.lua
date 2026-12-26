local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local FFlagSduiSamePoolFeedItemSpacing = require(parent.SharedFlags).FFlagSduiSamePoolFeedItemSpacing

local function getSpacingAfterFeedItem(p: number?, p2: number, p3: number?, p4: number?, p5): number?
	if p == nil then
		return nil
	end

	if FFlagSduiSamePoolFeedItemSpacing and p4 ~= nil and p5 ~= nil and p5.continuesPreviousSection == true then
		return p4
	end

	if p2 == 1 and p3 ~= nil and p3 >= 0 then
		return p3
	end

	return p
end

return getSpacingAfterFeedItem