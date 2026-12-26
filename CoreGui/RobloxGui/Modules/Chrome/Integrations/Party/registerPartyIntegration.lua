local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local PartyIcon = require(script.Parent.PartyIcon)

local Service = require(Chrome.Service)
local ChromeIntegrationUtils = require(Chrome.Integrations.ChromeIntegrationUtils)
local GetFStringConnectTooltipLocalStorageKey = require(Chrome.Flags.GetFStringConnectTooltipLocalStorageKey)
local LocalStore = require(Chrome.ChromeShared.Service.LocalStore)

local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal

local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)
local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local React = require(CorePackages.Packages.React)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol

local SocialCommon = require(CorePackages.Workspace.Packages.SocialCommon)
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames

local FFlagAppChatDistinctUnibarEntryPoint = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAppChatDistinctUnibarEntryPoint

local FFlagKeepSideSheetOpenBesideMenu = require(CorePackages.Workspace.Packages.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local FFlagShowPartyEntrypointInSideSheet = require(Chrome.Flags.FFlagShowPartyEntrypointInSideSheet)

local mappedSignal = MappedSignal.new(InExperienceAppChatModal.default.visibilitySignal.Event, function()
	return InExperienceAppChatModal:getVisible()
end)

return function(p: string, initialAvailability: number)
	local result = Service:register({
		id = p,
		sideSheetPlacement =
			if FFlagShowPartyEntrypointInSideSheet then SideSheetPlacement.Unibar else SideSheetPlacement.None,
		sideSheetOpenBehavior = if FFlagShowPartyEntrypointInSideSheet and FFlagKeepSideSheetOpenBesideMenu
			then SideSheetOpenBehavior.WindowBesideSheet
			else nil,
		label = "Feature.Squads.Label.Party",

		activated = function()
			if InExperienceAppChatModal:getVisible() then
				InExperienceAppChatModal.default:setVisible(false)
			else
				ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
					local inputModeStore = Responsive.GetInputModeStore(false)
					if inputModeStore.getLastInputType(false) == Responsive.Input.Directional then
						FocusUtils.FocusOffChrome()
					end
					if FFlagAppChatDistinctUnibarEntryPoint then
						InExperienceAppChatModal.default:setVisible(true, ChatEntryPointNames.ChromeUnibar)
					else
						InExperienceAppChatModal.default:setVisible(true)
					end
				end)
			end
			LocalStore.storeForLocalPlayer(GetFStringConnectTooltipLocalStorageKey(), true)
		end,
		isActivated = mappedSignal,
		components = {
			Icon = function(props)
				return React.createElement(PartyIcon, {
					integrationId = p,
					isIconVisible = props.visible,
				})
			end,
		},
		initialAvailability = initialAvailability,
	})

	local InExperienceRobloxParty = Symbol.named("InExperienceRobloxParty")
	InExperienceAppChatModal.default.visibilitySignal.Event:Connect(function(flag)
		if flag then
			MouseIconOverrideService.push(InExperienceRobloxParty, Enum.OverrideMouseIconBehavior.ForceShow)
		else
			MouseIconOverrideService.pop(InExperienceRobloxParty)
		end
	end)

	return result
end