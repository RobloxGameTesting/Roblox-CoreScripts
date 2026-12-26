local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent
local React = require(parent.React)

local GiftAgeCheckView = require(script.Parent.GiftAgeCheckView)
local useGiftAgeCheckViewModel = require(script.Parent.useGiftAgeCheckViewModel)

local function GiftAgeCheckContainer(seconds)
	local giftAgeCheckViewModel = useGiftAgeCheckViewModel(seconds)
	return React.createElement(GiftAgeCheckView, giftAgeCheckViewModel)
end

return GiftAgeCheckContainer