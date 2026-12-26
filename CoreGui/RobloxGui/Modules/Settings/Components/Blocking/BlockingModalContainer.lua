local CorePackages = game:GetService("CorePackages")
local Modules = game:GetService("CoreGui").RobloxGui.Modules

local React = require(CorePackages.Packages.React)
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local isNewInGameMenuEnabled = require(Modules.isNewInGameMenuEnabled)

local UIBlox = require(CorePackages.Packages.UIBlox)
local Toast = UIBlox.App.Dialog.Toast

local ActionModal = require(script.Parent.ActionModal)

local function BlockingModalContainer(props)
	local player = props.player
	local closeModal = props.closeModal
	local blockingUtility = props.blockingUtility or BlockingUtility
	local analytics = props.analytics
	local source = props.source
	local onBlockingSuccess = props.onBlockingSuccess

	local screenSize, setScreenSize = React.useState(Vector2.new(1000, 1000))
	local show, setShow = React.useState(false)

	local block = React.useCallback(function()
		local blockPlayerAsync = blockingUtility:BlockPlayerAsync(player)

		if blockPlayerAsync then
			analytics:action("SettingsHub", "blockUser", {
				blockeeUserId = player.UserId,
				source = source,
			})
			if onBlockingSuccess then
				onBlockingSuccess()
			end
			closeModal()
		else
			setShow(true)
		end
	end, { closeModal, player, analytics, source, onBlockingSuccess })

	local blockAndReport = React.useCallback(function()
		block()

		local source2 = source or "BlockingModal"

		if isNewInGameMenuEnabled() then
			local InGameMenuInit = require(Modules.InGameMenuInit)
			InGameMenuInit.openReportDialog(player, source2)
		else
			local ReportAbuseMenuContainerPage = require(Modules.Settings.Pages.ReportAbuseMenuContainerPage)
			ReportAbuseMenuContainerPage:ReportPlayer(player, source2)
		end
	end, { block, player, source })

	local localization = useLocalization({
		titleKey = {
			"Feature.BlockingModal.Heading.BlockUser",
			DisplayName = player.DisplayName,
		},
		bodyKey = "Feature.BlockingModal.Message.BlockConfirmation.FriendsRename",
		cancelTextKey = "Feature.BlockingModal.Action.Cancel",
		blockTextKey = "Feature.BlockingModal.Action.Block",
		blockAndReportTextKey = "Feature.BlockingModal.Action.BlockAndReport",
		blockingFailed = "Feature.Toast.NetworkingError.SomethingIsWrong",
	})

	if show then
		return React.createElement(Toast, {
			duration = 3,
			show = show,
			toastContent = {
				toastTitle = localization.blockingFailed,
				onDismissed = closeModal,
			},
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		[React.Change.AbsoluteSize] = function(guiObject)
			setScreenSize(guiObject.AbsoluteSize)
		end,
	}, {
		BlockingModal = React.createElement(ActionModal, {
			screenSize = screenSize,
			title = localization.titleKey,
			body = localization.bodyKey,
			blockText = localization.blockTextKey,
			blockAndReportText = localization.blockAndReportTextKey,
			cancelText = localization.cancelTextKey,

			cancel = closeModal,
			block = block,
			blockAndReport = blockAndReport,
		}),
	})
end

return BlockingModalContainer