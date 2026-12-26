local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AdsManagerMenuButtonView = require(script.Parent.AdsManagerMenuButtonView)
local useAdsManagerMenuButtonViewModel = require(script.Parent.useAdsManagerMenuButtonViewModel)

local function AdsManagerMenuButton(props)
	local adsManagerMenuButtonViewModel = useAdsManagerMenuButtonViewModel(props)
	return React.createElement(AdsManagerMenuButtonView, adsManagerMenuButtonViewModel)
end

return AdsManagerMenuButton