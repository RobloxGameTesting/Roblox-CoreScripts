local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local VRService = game:GetService("VRService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local Constants = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants
local Shimmer = require(RobloxGui.Modules.Shimmer)
local GetFFlagDisplayChannelNameOnErrorPrompt = require(RobloxGui.Modules.Flags.GetFFlagDisplayChannelNameOnErrorPrompt)

local FFlagLuaSupportMicroGamepadPreferredInput = require(CorePackages.Workspace.Packages.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local localizeErrorCodeString = settings():GetFFlag("LocalizeErrorCodeString")

local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut, 0, false, 0)

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function attemptTranslate(p, text, p2) -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return localization:Format(p, p2)
	end)
	return success and result or text
end

local functions = {}
function functions.Default()
	return Create("Frame")({
		Name = "ErrorPrompt",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Constants.COLORS.FLINT,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, Constants.ERROR_PROMPT_MAX_WIDTH.Default, 0, Constants.ERROR_PROMPT_HEIGHT.Default),
		Visible = false,
		AutoLocalize = false,
		ZIndex = 8, Create("UIListLayout")({
			Name = "PromptLayout",
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		Create("UIScale")({
			Name = "PromptScale",
			Scale = 0,
		}),
		Create("Frame")({
			Name = "TitleFrame",
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, Constants.ERROR_TITLE_FRAME_HEIGHT.Default),
			BorderSizePixel = 0,
			ZIndex = 8, Create("UIPadding")({
				Name = "TitleFramePadding",
				PaddingBottom = UDim.new(0, 11),
				PaddingTop = UDim.new(0, 11),
			}),
			Create("TextLabel")({
				Name = "ErrorTitle",
				TextColor3 = Constants.COLORS.WHITE,
				TextSize = 25,
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Font = Enum.Font.SourceSansSemibold,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 8,
			}),
		}),
		Create("Frame")({
			Name = "SplitLine",
			LayoutOrder = 2,
			Size = UDim2.new(1, -2 * Constants.SIDE_PADDING, 0, Constants.SPLIT_LINE_THICKNESS),
			BackgroundColor3 = Constants.COLORS.PUMICE,
			BorderSizePixel = 0,
			ZIndex = 8,
		}),
		Create("Frame")({
			Name = "MessageArea",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 1, -Constants.ERROR_TITLE_FRAME_HEIGHT.Default - Constants.SPLIT_LINE_THICKNESS),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8, Create("UIPadding")({
				Name = "MessageAreaPadding",
				PaddingBottom = UDim.new(0, Constants.SIDE_PADDING),
				PaddingLeft = UDim.new(0, Constants.SIDE_PADDING),
				PaddingRight = UDim.new(0, Constants.SIDE_PADDING),
				PaddingTop = UDim.new(0, Constants.SIDE_PADDING),
			}),
			Create("Frame")({
				Name = "ErrorFrame",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 8, Create("UIListLayout")({
					Name = "ErrorFrameLayout",
					Padding = UDim.new(0, Constants.LAYOUT_PADDING),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Create("TextLabel")({
					Name = "ErrorMessage",
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 1, -Constants.BUTTON_HEIGHT - Constants.LAYOUT_PADDING),
					TextSize = 20,
					TextColor3 = Constants.COLORS.PUMICE,
					ZIndex = 8,
					BackgroundTransparency = 1,
					TextWrapped = true,
					Font = Enum.Font.SourceSans,
				}),
				Create("Frame")({
					Name = "ButtonArea",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, Constants.BUTTON_HEIGHT),
					ZIndex = 8,
					LayoutOrder = 2,
					SelectionGroup = true,
					SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
					SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
					SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
					SelectionBehaviorRight = Enum.SelectionBehavior.Stop, Create("UIGridLayout")({
						Name = "ButtonLayout",
						CellPadding = UDim2.new(0, Constants.BUTTON_CELL_PADDING, 0, 0),
						CellSize = UDim2.new(1, 0, 0, Constants.BUTTON_HEIGHT),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				}),
			}),
		}),
	})
end

local functions2 = {}
function functions2.Default(text, layoutOrder, flag)
	return Create("ImageButton")({
		Name = text .. "Button",
		BackgroundTransparency = 1,
		ImageColor3 = flag and Constants.COLORS.WHITE or Constants.COLORS.PUMICE,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 0),
		Image = flag and Constants.PRIMARY_BUTTON_TEXTURE or Constants.SECONDARY_BUTTON_TEXTURE,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(8, 8, 9, 9),
		LayoutOrder = layoutOrder,
		ZIndex = 8, Create("TextLabel")({
			Name = "ButtonText",
			Text = text,
			Size = UDim2.new(1, 0, 1, 0),
			TextColor3 = flag and Constants.COLORS.SLATE or Constants.COLORS.PUMICE,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Font = Enum.Font.SourceSans,
			TextSize = 20,
			ZIndex = 8,
		}),
	})
end

local ErrorPrompt = {}
ErrorPrompt.__index = ErrorPrompt

function ErrorPrompt.new(key, data)
	local self = setmetatable({}, ErrorPrompt)
	self._frame = key and functions[key]() or functions.Default()

	self._isOpen = false
	self._openAnimation = TweenService:Create(self._frame.PromptScale, tweenInfo, { Scale = 1 })
	self._closeAnimation = TweenService:Create(self._frame.PromptScale, tweenInfo, { Scale = 0 })
	self._buttonCount = 0
	self._playAnimation = true
	self._hideErrorCode = false
	self._menuIsOpenKey = "ErrorPrompt"

	if data then
		if data.PlayAnimation ~= nil then
			self._playAnimation = data.PlayAnimation
		end

		if data.HideErrorCode ~= nil then
			self._hideErrorCode = data.HideErrorCode
		end

		if data.MenuIsOpenKey ~= nil then
			self._menuIsOpenKey = data.MenuIsOpenKey
		end

		local errorMessage = self._frame.MessageArea.ErrorFrame.ErrorMessage
		errorMessage.TextScaled = data.MessageTextScaled or false
	end

	if not VRService.VREnabled and UserInputService.GamepadEnabled then
		GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
			if self._isOpen and GuiService.SelectedCoreObject == nil then
				GuiService:Select(self._frame.MessageArea.ErrorFrame.ButtonArea)
			end
		end)
	end

	return self
end

local function sinkInput(_, _, _)
	return Enum.ContextActionResult.Sink
end

function ErrorPrompt:_open(text, p, p2)
	self:setErrorText(text, p, p2)
	self:_resizeHeight(RobloxGui.AbsoluteSize.Y)
	if not self._isOpen then
		MouseIconOverrideService.push("ErrorPromptOverride", Enum.OverrideMouseIconBehavior.ForceShow)
		GuiService:SetMenuIsOpen(true, self._menuIsOpenKey)
		self._frame.Visible = true
		self._isOpen = true
		if self._playAnimation then
			self._openAnimation:Play()
			self._openAnimation.Completed:wait()
		end

		self._frame.PromptScale.Scale = 1
	end

	if
		self._isOpen
		and (
			VRService.VREnabled
			or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or FFlagLuaSupportMicroGamepadPreferredInput
				and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		)
	then
		GuiService:Select(self._frame.MessageArea.ErrorFrame.ButtonArea)
	end

	ContextActionService:BindCoreAction(
		"ErrorPromptAction",
		sinkInput,
		false,
		Enum.KeyCode.ButtonSelect,
		Enum.KeyCode.ButtonStart
	)
end

function ErrorPrompt:_close()
	if self._isOpen then
		MouseIconOverrideService.pop("ErrorPromptOverride")
		GuiService:SetMenuIsOpen(false, self._menuIsOpenKey)
		self._isOpen = false
		if self._playAnimation then
			self._closeAnimation:Play()
			self._closeAnimation.Completed:wait()
		else
			self._frame.PromptScale.Scale = 0
		end
		self._frame.Visible = false
		ContextActionService:UnbindCoreAction("ErrorPromptAction")
	end
end

function ErrorPrompt:setParent(parent)
	self._frame.Parent = parent
end

function ErrorPrompt:setErrorText(text, p, value)
	local errorMessage = self._frame.MessageArea.ErrorFrame.ErrorMessage
	local robloxClientChannel = RunService:GetRobloxClientChannel()
	if self._hideErrorCode then
		errorMessage.Text = text
	elseif localizeErrorCodeString then
		local value2 = -1
		if p then
			value2 = p.Value
		end
		local text2 = ("Error Code: %d"):format(value2)

		local errorCode = attemptTranslate("InGame.ConnectionError.Message.ErrorCode", text2, { -- inferred equivalent call
			ERROR_CODE = tostring(value2),
		})
		local text3
		if GetFFlagDisplayChannelNameOnErrorPrompt() and value and robloxClientChannel then
			local formatted = localization:Format("InGame.ConnectionError.Message.ChannelName", {
				CHANNEL_NAME = robloxClientChannel,
			})
				or ("Channel: %s"):format(robloxClientChannel)

			text3 = ("%s\n(%s, %s)"):format(text, errorCode, formatted)
		end
		if not text3 then
			text3 = ("%s\n(%s)"):format(text, errorCode)
		end
		errorMessage.Text = text3
	elseif p then
		errorMessage.Text = ("%s\n(Error Code: %d)"):format(text, p.Value)
	else
		errorMessage.Text = ("%s\n(Error Code: -1)"):format(text)
	end
end

function ErrorPrompt:setErrorTitle(text, p)
	if not text then
		return
	end
	local errorTitle = self._frame.TitleFrame.ErrorTitle
	if p then
		errorTitle.Text = attemptTranslate(p, text) -- inferred equivalent call
	else
		errorTitle.Text = text
	end
end

function ErrorPrompt:onErrorChanged(text, p, p2)
	if text == "" then
		self:_close()
	elseif text ~= "" then
		self:_open(text, p, p2)
	end
end

function ErrorPrompt:_relayout()
	local buttonArea = self._frame.MessageArea.ErrorFrame.ButtonArea
	if self._buttonCount == 0 then
		buttonArea.Visible = false
	else
		local xOffset = (
			self._frame.Size.X.Offset
			- (self._buttonCount - 1) * Constants.BUTTON_CELL_PADDING
			- 2 * Constants.SIDE_PADDING
		)
			/ self._buttonCount
		buttonArea.Visible = true
		buttonArea.ButtonLayout.CellSize = UDim2.new(0, xOffset, 0, Constants.BUTTON_HEIGHT)
	end
end

function ErrorPrompt:clearButtons()
	local buttonArea = self._frame.MessageArea.ErrorFrame.ButtonArea
	if self._primaryShimmer then
		self._primaryShimmer = nil
	end

	local children = buttonArea:GetChildren()
	for _, child in pairs(children) do
		if child.name ~= "ButtonLayout" then
			child:Destroy()
		end
	end
end

function ErrorPrompt:updateButtons(items, key)
	if not items then
		items = {}
	end
	if not key then
		key = "Default"
	end

	self:clearButtons()

	local buttonArea = self._frame.MessageArea.ErrorFrame.ButtonArea

	local buttonCount = 0
	for _, item in pairs(items) do
		local text = item.Text
		if item.LocalizationKey then
			text = attemptTranslate(item.LocalizationKey, item.Text) -- inferred equivalent call
		end
		local guiObject = functions2[key](text, item.LayoutOrder, item.Primary)
		if item.Primary then
			self._primaryShimmer = Shimmer.new(guiObject, "PrimaryButton")
		end
		guiObject.Parent = buttonArea
		guiObject.Activated:connect(item.Callback)
		buttonCount += 1
	end

	if self._buttonCount ~= buttonCount then
		self._buttonCount = buttonCount
		self:_relayout()
	end
end

function ErrorPrompt:primaryShimmerPlay()
	if self._primaryShimmer then
		self._primaryShimmer:play()
	end
end

function ErrorPrompt:primaryShimmerStop()
	if self._primaryShimmer then
		self._primaryShimmer:stop()
	end
end

function ErrorPrompt:resizeWidthAndHeight(p, p2)
	self:_resizeWidth(p)
	self:_resizeHeight(p2)
	self:_relayout()
end

function ErrorPrompt:_resizeWidth(p)
	local offset = self._frame.Size.X.Offset
	local xOffset = p - 2 * Constants.SIDE_MARGIN

	if xOffset > Constants.ERROR_PROMPT_MAX_WIDTH.Default then
		if offset == Constants.ERROR_PROMPT_MAX_WIDTH.Default then
			return
		end
		xOffset = Constants.ERROR_PROMPT_MAX_WIDTH.Default
	end

	if xOffset < Constants.ERROR_PROMPT_MIN_WIDTH.Default then
		if offset == Constants.ERROR_PROMPT_MIN_WIDTH.Default then
			return
		end
		xOffset = Constants.ERROR_PROMPT_MIN_WIDTH.Default
	end

	self._frame.Size = UDim2.new(0, xOffset, 0, self._frame.Size.Y.Offset)
end

function ErrorPrompt:_resizeHeight(p)
	local errorMessage = self._frame.MessageArea.ErrorFrame.ErrorMessage
	local vector2 = Vector2.new(self._frame.Size.X.Offset - 2 * Constants.SIDE_PADDING, 1000)
	local textSize = TextService:GetTextSize(errorMessage.Text, errorMessage.TextSize, errorMessage.Font, vector2)

	local yOffset = Constants.ERROR_TITLE_FRAME_HEIGHT.Default
		+ textSize.Y
		+ Constants.SPLIT_LINE_THICKNESS
		+ Constants.BUTTON_HEIGHT
		+ Constants.LAYOUT_PADDING
		+ 2 * Constants.SIDE_PADDING
		+ 1

	local difference = p - 2 * Constants.VERTICAL_MARGIN
	yOffset = math.min(yOffset, difference)
	yOffset = math.max(yOffset, Constants.ERROR_PROMPT_MIN_HEIGHT.Default)

	self._frame.Size = UDim2.new(0, self._frame.Size.X.Offset, 0, yOffset)
end

return ErrorPrompt