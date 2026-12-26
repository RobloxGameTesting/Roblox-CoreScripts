local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local UIBlox = require(CorePackages.Packages.UIBlox)
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local useStyle = UIBlox.Core.Style.useStyle

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Cryo = require(CorePackages.Packages.Cryo)

local HighlightModeVariants = require(CorePackages.Workspace.Packages.InGameAssetReporting).HighlightModeVariants
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagHighlightModePreciseSelectionEnabled = SharedFlags.FFlagHighlightModePreciseSelectionEnabled

local object
if FFlagHighlightModePreciseSelectionEnabled then
	local LocalizationService = game:GetService("LocalizationService")
	local localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
	object = localization.new(LocalizationService.RobloxLocaleId)
end

local function fn(variant, style)
	local v = {
		RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription1"),
		RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription2"),
		RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription3"),
	}

	if variant ~= HighlightModeVariants.Default then
		v = {
			object:Format("Feature.ReportAbuse.Label.SelectInSceneDescriptionPrecise1"),
			RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription2"),
			RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription3"),
		}
	end

	local mapped = Cryo.List.map(v, function(p, layoutOrder)
		return React.createElement(StyledTextLabel, {
			text = "• " .. p,
			fontStyle = style.Font.Body,
			colorStyle = style.Theme.TextEmphasis,
			layoutOrder = layoutOrder,
			automaticSize = Enum.AutomaticSize.XY,
		})
	end)
	local children = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 30),
		}),
	}
	for i, child in ipairs(mapped) do
		children["Subheading" .. i] = child
	end
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Position = UDim2.new(0.5, 0, 0, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		LayoutOrder = 1,
	}, children)
end

local function SelectInSceneReportMenu(props)
	local style = useStyle()

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 30),
		}),
		Padding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 15) }),
		Title = React.createElement(StyledTextLabel, {
			text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Heading.ReportUsingSelectInScene"),
			fontStyle = style.Font.Header1,
			colorStyle = style.Theme.TextEmphasis,
			layoutOrder = 0,
			automaticSize = Enum.AutomaticSize.XY,
		}),
		SubheadingFrame = if props.variant
			then fn(props.variant, style)
			else React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Position = UDim2.new(0.5, 0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				LayoutOrder = 1,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 30),
				}),
				Subheading1 = React.createElement(StyledTextLabel, {
					text = "• " .. RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription1"),
					fontStyle = style.Font.Body,
					colorStyle = style.Theme.TextEmphasis,
					layoutOrder = 0,
					automaticSize = Enum.AutomaticSize.XY,
				}),
				Subheading2 = React.createElement(StyledTextLabel, {
					text = "• " .. RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription2"),
					fontStyle = style.Font.Body,
					colorStyle = style.Theme.TextEmphasis,
					layoutOrder = 1,
					automaticSize = Enum.AutomaticSize.XY,
				}),
				Subheading3 = React.createElement(StyledTextLabel, {
					text = "• " .. RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectInSceneDescription3"),
					fontStyle = style.Font.Body,
					colorStyle = style.Theme.TextEmphasis,
					layoutOrder = 2,
					automaticSize = Enum.AutomaticSize.XY,
				}),
			}),
		EnterSelectInSceneButton = React.createElement(Button, {
			text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Action.EnterSceneReporting"),
			buttonType = ButtonType.PrimarySystem,
			standardSize = StandardButtonSize.Small,
			layoutOrder = 2,
			position = UDim2.new(0.5, 0, 0, 0),
			anchorPoint = Vector2.new(0.5, 0),
			fitContent = true,
			onActivated = function()
				local SafetyService = game:GetService("SafetyService")
				local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")

				if game:GetEngineFeature("ExperienceStateCaptureIsInBackground") then
					local isInBackgroundChangedConnection
					isInBackgroundChangedConnection = ExperienceStateCaptureService:GetPropertyChangedSignal("IsInBackground")
						:Connect(function()
							if not isInBackgroundChangedConnection.Connected then
								return
							end

							if not ExperienceStateCaptureService.IsInBackground then
								props.hideReportTab()
								isInBackgroundChangedConnection:Disconnect()
							end
						end)
				end

				SafetyService.IsCaptureModeForReport = true
				ExperienceStateCaptureService:ToggleCaptureMode()
			end,
		}),
	})
end

return SelectInSceneReportMenu