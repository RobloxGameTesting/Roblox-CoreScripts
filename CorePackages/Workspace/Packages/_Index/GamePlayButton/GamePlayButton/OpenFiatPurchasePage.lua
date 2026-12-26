local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function openFiatPurchasePage(detail, onClose)
	return function(object)
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
			extraProps = {
				titleKey = "Feature.PaidAccessPurchases.Webview.Title.Checkout",
				onClose = onClose,
			},
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			object:dispatch(navigateDown(v))
		end
	end
end

return openFiatPurchasePage