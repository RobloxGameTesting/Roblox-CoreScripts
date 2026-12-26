local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Selectors = require(parent.NavigationRodux).Selectors
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local accessResponseEnum = require(parent.AmpUpsell).AmpEnums.AccessResponseEnum
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local getLegacyNavigationStore =
	if FFlagSignalsNavP3Dispatch then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

return function(callback, p: number)
	if not (p and p > 0) then
		return nil
	end

	return function(object, granted, p2)
		if not object or not object.getState or not object.dispatch then
			return
		end

		if granted == accessResponseEnum.Granted then
			task.delay(p / 1000, function()
				local currentPageName
				if FFlagSignalsNavP3Dispatch then
					currentPageName = getLegacyNavigationStore(false).getCurrentPageName(false)
				else
					currentPageName = Selectors.selectCurrentPageName(object:getState())
				end
				if currentPageName == AppPage.AmpWizardContainer then
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.back(true)
					else
						object:dispatch(navigateBack(true))
					end
				end
				callback(granted, p2)
			end)
		else
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.back(true)
			else
				object:dispatch(navigateBack(true))
			end
			callback(granted, p2)
		end
	end
end