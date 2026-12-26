local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local parent = InGameAssetReporting.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local UIBlox = require(parent.UIBlox)
local withLocalization = require(parent.Localization).withLocalization

local Constants = require(InGameAssetReporting.InGameAssetReportUI.Resources.Constants)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local IpErrorCodes = Constants.IpErrorCodes

local v = {
	titleKey = "Feature.ReportAbuse.Heading.IpNoReportableContent",
	descriptionKey = "Feature.ReportAbuse.Description.IpNoReportableContent",
	showReportExperience = true,
}

local v2 = {
	titleKey = "InGame.CommonUI.Title.Error",
	descriptionKey = "Feature.ReportAbuse.Description.IpGenericError",
	showReportExperience = false,
}

local byErrorCode = {
	[IpErrorCodes.ClientNoAssetsExtracted] = v,
	[IpErrorCodes.NoEligibleContents] = v,
	[IpErrorCodes.Unknown] = v2,
}

local options = {
	stiffness = 400,
	damping = 40,
	mass = 1,
}

local function InGameAssetIPInfringementErrorModal(data)
	local state, setState = React.useState(true)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, function()
		if not state then
			data.onBack()
		end
	end)

	local result = React.useMemo(function()
		return if state then 0 else 1
	end, { state })

	React.useEffect(function()
		fn(ReactOtter.spring(result, options))
	end, { result })

	local onActivated = React.useCallback(function()
		setState(false)
	end, { setState })

	local v = if data.errorCode and byErrorCode[data.errorCode] then byErrorCode[data.errorCode] else v2

	return withLocalization({
		errorBack = "Feature.ReportAbuse.Action.ErrorModalGoBack",
		reportExperience = "Feature.ReportAbuse.Action.IpReportExperience",
		title = v.titleKey,
		description = v.descriptionKey,
	})(function(props)
		local buttons = {}

		if v.showReportExperience and data.onReportExperience then
			table.insert(buttons, {
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = data.onReportExperience,
					text = props.reportExperience,
					isLoading = data.isReportExperienceLoading,
					isDisabled = data.isReportExperienceLoading,
				},
			})
			table.insert(buttons, {
				buttonType = ButtonType.Secondary,
				props = {
					onActivated = onActivated,
					text = props.errorBack,
				},
			})
		else
			table.insert(buttons, {
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = onActivated,
					text = props.errorBack,
				},
			})
		end

		return React.createElement("TextButton", {
			AutoButtonColor = false,
			BorderSizePixel = 0,
			BackgroundTransparency = animatedBinding:map(function(value: number)
				return value + 0.3
			end),
			BackgroundColor3 = Color3.fromHex("#000000"),
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[React.Event.Activated] = onActivated,
			ZIndex = 10,
		}, {
			Alert = React.createElement(InteractiveAlert, {
				screenSize = data.screenSize,
				title = props.title,
				bodyText = props.description,
				anchorPoint = Vector2.new(0.5, 0.5),
				position = animatedBinding:map(function(alpha)
					return UDim2.new(0.5, 0, 0.5, 0):Lerp(UDim2.new(0.5, 0, -0.5, 0), alpha)
				end),
				buttonStackInfo = { buttons = buttons },
			}),
		})
	end)
end

return React.memo(InGameAssetIPInfringementErrorModal)