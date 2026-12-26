local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local useNavigation = require(AvatarWorkshop.Hooks.useNavigation)
local EmotesPageTypes = require(script.Parent.EmotesPageTypes)
local EmotesPageView = require(script.Parent.EmotesPageView)
local useEmotesPageViewModel = require(script.Parent.useEmotesPageViewModel)

local function EmotesPageContainer(_)
	local navigation = useNavigation()
	local param = navigation.getParam("pageData")

	local emotesPageViewModel = useEmotesPageViewModel({ pageData = param })
	return React.createElement(EmotesPageView, emotesPageViewModel)
end

return EmotesPageContainer