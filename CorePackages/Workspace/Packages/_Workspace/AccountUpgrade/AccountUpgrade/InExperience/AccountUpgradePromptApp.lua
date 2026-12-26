local Players = game:GetService("Players")

local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local CoreScriptsRootProvider = require(parent.CoreScriptsRoactCommon).CoreScriptsRootProvider
local InExperienceProviderContainer = require(parent.InExperienceContainer).InExperienceProviderContainer

local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local AccountUpgradeContainer = require(AccountUpgrade.Components.AccountUpgradeContainer)
local AccountUpgradeSuccessView = require(AccountUpgrade.SuccessModal.AccountUpgradeSuccessView)
local respawnIntoExperience = require(script.Parent.respawnIntoExperience)
local resolveSuccessIdentity = require(script.Parent.resolveSuccessIdentity)

local FStringAccountUpgradeLinkedAccountType = require(AccountUpgrade.Flags.FStringAccountUpgradeLinkedAccountType)

local function AccountUpgradePromptApp(props)
	local gui, setGui = React.useState(nil)
	local state, setState = React.useState(nil)

	local localPlayer = Players.LocalPlayer

	local name = if localPlayer then localPlayer.Name else nil

	local onComplete = props.onComplete
	local onSignUpComplete = React.useCallback(function(p)
		if p.isSuccess then
			setState(p)
		end
	end, {})

	local callback = React.useCallback(function()
		if state ~= nil then
			onComplete(state)
		end
	end, { onComplete, state })

	local onRespawnNow = React.useCallback(function()
		callback()
		respawnIntoExperience()
	end, { callback })

	local children

	if state ~= nil then
		local successIdentity = resolveSuccessIdentity(state, {
			username = name,
			displayName = if localPlayer then localPlayer.DisplayName else nil,
		})

		children = React.createElement(AccountUpgradeSuccessView, {
			userId = if localPlayer then localPlayer.UserId else 0,
			displayName = successIdentity.displayName,
			username = successIdentity.username,
			didUsernameChange = successIdentity.didUsernameChange,
			linkedAccountType = FStringAccountUpgradeLinkedAccountType,
			onRespawnNow = onRespawnNow,
			onApplyLater = callback,
			onConfirm = callback,
			hasBackdrop = true,
		})
	else
		children = React.createElement(AccountUpgradeContainer, {
			flow = props.flow,
			hasBackdrop = true,
			currentUsername = name,
			onClose = props.onDismiss,
			onSignUpComplete = onSignUpComplete,
		})
	end

	return React.createElement(CoreScriptsRootProvider, {}, {
		ModalFix = React.createElement("ImageButton", {
			BackgroundTransparency = 1,
			Modal = true,
			Size = UDim2.fromOffset(0, 0),
		}),

		Overlay = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			ref = setGui,
		}),

		Content = if gui
			then React.createElement(Foundation.OverlayProvider, { gui = gui }, {
				Providers = React.createElement(InExperienceProviderContainer, {}, children),
			})
			else nil,
	})
end

return AccountUpgradePromptApp