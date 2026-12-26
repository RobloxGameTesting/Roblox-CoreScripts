local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local VRService = game:GetService("VRService")

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local enums = require(CorePackages.Workspace.Packages.SocialLuaAnalytics).Analytics.Enums
local eventNames = require(CorePackages.Workspace.Packages.CapturesInExperience).Analytics.EventNames
local Utility = require(RobloxGui.Modules.Settings.Utility)
local Theme = require(RobloxGui.Modules.Settings.Theme)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local contexts = enums.Contexts
local eventTypes = enums.EventTypes

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()
	local isRecording = false

	local recordingEvent = Instance.new("BindableEvent")
	recordingEvent.Name = "RecordingEvent"
	newPage.RecordingChanged = recordingEvent.Event
	function newPage:IsRecording()
		return isRecording
	end
	local iconscontrolsscreenrecord = uiblox["icons/controls/screenrecord"]
	newPage.TabHeader.TabLabel.Icon.Text = iconscontrolsscreenrecord.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconscontrolsscreenrecord.variant]
	newPage.TabHeader.Name = "RecordTab"
	newPage.TabHeader.TabLabel.Title.Text = "Record"

	local function onVREnabled() -- 1 equivalent call inferred from this helper
		newPage.TabHeader.Visible = not VRService.VREnabled
	end
	onVREnabled() -- inferred equivalent call
	VRService:GetPropertyChangedSignal("VREnabled"):connect(onVREnabled)

	newPage.Page.Name = "Record"

	local function makeTextLabel(name, text, flag, parent, layoutOrder)
		local xOffset = 10
		local v = 0
		local v2 = 10
		local textSize = Theme.textSize(24)
		local font = Theme.font(Enum.Font.SourceSans)

		if flag then
			xOffset = 10
			v = 0
			v2 = 0
			textSize = Theme.textSize(36)
			font = Theme.font(Enum.Font.SourceSansBold, "Bold")
		end

		local frame = Create("Frame")(
			{
				Name = name .. "Container",
				BackgroundTransparency = 1,
				ZIndex = 2,
				LayoutOrder = layoutOrder,
				Parent = parent,
			}
		)
		local textLabel = Create("TextLabel")(
			{
				Name = name,
				BackgroundTransparency = 1,
				Text = text,
				TextWrapped = true,
				Font = font,
				TextSize = textSize,
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.new(0, xOffset, 0, 0),
				Size = UDim2.new(1, -(xOffset + v), 1, 0),
				ZIndex = 2,
				Parent = frame,
			}
		)
		local function onResized(kind: string) -- 1 equivalent call inferred from this helper
			if kind == "AbsoluteSize" then
				local textSize = TextService:GetTextSize(
					text,
					textLabel.TextSize,
					textLabel.Font,
					Vector2.new(parent.AbsoluteSize.X - xOffset - v, 10000)
				)
				frame.Size = UDim2.new(1, 0, 0, textSize.Y + v2)
			end
		end
		onResized("AbsoluteSize") -- inferred equivalent call
		parent.Changed:connect(onResized)

		return textLabel, frame
	end

	function newPage:SetHub(hubRef)
		newPage.HubRef = hubRef

		local function fn()
			newPage.HubRef:SetVisibility(false, true)
		end

		makeTextLabel("ScreenshotTitle", "Screenshot", true, newPage.Page, 1)
		makeTextLabel(
			"ScreenshotBody",
			"By clicking the 'Take Screenshot' button, the menu will close and take a screenshot and save it to your computer.",
			false,
			newPage.Page,
			2
		)

		newPage.ScreenshotButtonRow, newPage.ScreenshotButton = Utility:AddButtonRow(
			newPage,
			"ScreenshotButton",
			"Take Screenshot",
			UDim2.new(0, 300, 0, 44),
			fn
		)
		newPage.ScreenshotButtonRow.LayoutOrder = 3

		makeTextLabel("VideoTitle", "Video", true, newPage.Page, 4)
		makeTextLabel(
			"VideoBody",
			"By clicking the 'Record Video' button, the menu will close and start recording your screen.",
			false,
			newPage.Page,
			5
		)

		local buttonRow, button = Utility:AddButtonRow(
			newPage,
			"RecordButton",
			"Record Video",
			UDim2.new(0, 300, 0, 44),
			fn
		)
		buttonRow.LayoutOrder = 6
		button.MouseButton1Click:connect(function()
			RbxAnalyticsService:SendEventDeferred("mobile", contexts.Captures, eventTypes.ButtonClick, {
				btn = if not isRecording
					then eventNames.CapturesLegacyVideoRecordActivated
					else eventNames.CapturesLegacyVideoRecordDeactivated,
			})
			recordingEvent:Fire(not isRecording)
		end)

		local gameOptions = settings():FindFirstChild("Game Options")
		if gameOptions then
			gameOptions.VideoRecordingChangeRequest:connect(function(p)
				isRecording = p
				if p then
					button.RecordButtonTextLabel.Text = "Stop Recording"
				else
					button.RecordButtonTextLabel.Text = "Record Video"
				end
			end)
		end

		button.Activated:Connect(function()
			CoreGui:ToggleRecording()
		end)
		newPage.ScreenshotButton.Activated:Connect(function()
			CoreGui:TakeScreenshot()
		end)

		newPage.Page.Size = UDim2.new(1, 0, 0, 400)
	end

	return newPage
end

local newPage = Initialize()

newPage.Displayed.Event:connect(function(flag)
	if flag then
		GuiService.SelectedCoreObject = newPage.ScreenshotButton
	end
end)

return newPage