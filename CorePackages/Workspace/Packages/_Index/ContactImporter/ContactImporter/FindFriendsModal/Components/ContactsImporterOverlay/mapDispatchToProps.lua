local parent = script.Parent.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local parent2 = parent.Parent

local NetworkingUserSettings = dependencies.NetworkingUserSettings
local updateContactImporterModalLogic = dependencies.SocialModalsCommon.Actions.UpdateContactImporterModalLogic

local AppPage = require(parent2.RobloxAppEnums).AppPage
local NavigationRodux = require(parent2.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent2.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent2.RobloxAppNavigation).NavigationCommands else nil

local ToastRodux = require(parent2.ToastRodux)

local function mapDispatchToProps(callback)
	return {
		hideContactImporterModal = function()
			return callback(updateContactImporterModalLogic({
				hasOSPermissions = true,
				shouldShowContactImporterUpsellModal = false,
			}))
		end,
		getUserSettingsMetadata = function()
			return callback(NetworkingUserSettings.GetUserSettingsMetadata.API())
		end,
		openLearnMoreLink = function()
			local v = {
				name = AppPage.GenericWebPage,
				detail = "https://en.help.roblox.com/hc/articles/7416652004884",
				extraProps = { title = "" },
			}

			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				callback(NavigateDown(v, nil))
			end
		end,
		showToast = function(toastMessage)
			callback(ToastRodux.Actions.SetCurrentToastMessage({ toastMessage = toastMessage }))
		end,
	}
end

return mapDispatchToProps