local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Gifting = require(parent.Gifting)

local buildGiftItem = require(AvatarExperienceGifting.Utils.buildGiftItem)

local useGiftEligibility = Gifting.Hooks.useGiftEligibility

local function useAvatarItemGiftEligibility(p: string?, p2)
	local result = React.useMemo(function()
		local giftItem = buildGiftItem(p)
		return if giftItem ~= nil then { giftItem } else nil
	end, { p })

	return useGiftEligibility(result, p2)
end

return useAvatarItemGiftEligibility