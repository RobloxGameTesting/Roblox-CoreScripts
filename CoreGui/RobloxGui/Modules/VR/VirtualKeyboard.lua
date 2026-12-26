local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TextService = game:GetService("TextService")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local color = Color3.new(49 / 255, 49 / 255, 49 / 255)
local color2 = Color3.new(49 / 255, 49 / 255, 49 / 255)
local color3 = Color3.new(0, 162 / 255, 1)
local color4 = Color3.new(0, 162 / 255, 1)

local white = Color3.new(1, 1, 1)

local decoded = HttpService:JSONDecode('[\n  [\n    {\n      "a": 7,\n      "w": 0.8\n    },\n    "*",\n    "Q",\n    "W",\n    "E",\n    "R",\n    "T",\n    "Y",\n    "U",\n    "I",\n    "O",\n    "P",\n    {\n      "w": 1.8\n    },\n    "Delete"\n  ],\n  [\n    {\n      "w": 1.6\n    },\n    "Caps",\n    "A",\n    "S",\n    "D",\n    "F",\n    "G",\n    "H",\n    "J",\n    "K",\n    "L",\n    "?",\n    {\n      "h": 2,\n      "w2": 2.4,\n      "h2": 1,\n      "x2": -1.4,\n      "y2": 1\n    },\n    "Enter"\n  ],\n  [\n    {\n      "w": 2.2\n    },\n    "Shift",\n    "Z",\n    "X",\n    "C",\n    "V",\n    "B",\n    "N",\n    "M",\n    "."\n  ],\n  [\n    {\n      "w": 2.2\n    },\n    "123/sym",\n    {\n      "w": 8\n    },\n    "",\n    {\n      "w": 2.4\n    },\n    "<Speaker>"\n  ]\n]\n')

local httpServiceDecoded = HttpService:JSONDecode("[\n  [\n    {\n      \"a\": 7,\n      \"w\": 0.8\n    },\n    \"*\",\n    \"1\",\n    \"2\",\n    \"3\",\n    \"4\",\n    \"5\",\n    \"6\",\n    \"7\",\n    \"8\",\n    \"9\",\n    \"0\",\n    {\n      \"w\": 1.8\n    },\n    \"Delete\"\n  ],\n  [\n    {\n      \"w\": 1.6\n    },\n    \"!\",\n    \"@\",\n    \"#\",\n    \"$\",\n    \"%\",\n    \"^\",\n    \"&\",\n    \"(\",\n    \")\",\n    \"=\",\n    \"?\",\n    {\n      \"h\": 2,\n      \"w2\": 2.4,\n      \"h2\": 1,\n      \"x2\": -1.4,\n      \"y2\": 1\n    },\n    \"Enter\"\n  ],\n  [\n    {\n      \"w\": 1.2\n    },\n    \"/\",\n    \"-\",\n    \"+\",\n    \"_\",\n    \":\",\n    \";\",\n    \"'\",\n    \"\\\"\",\n    \",\",\n    \".\"\n  ],\n  [\n    {\n      \"w\": 2.2\n    },\n    \"abc\",\n    {\n      \"w\": 8\n    },\n    \"\",\n    {\n      \"w\": 2.4\n    },\n    \"<Speaker>\"\n  ]\n]\n")

local dict = {}

local keys = {
	"ASR_STATUS_OK",
	"ASR_STATUS_CANCELLED",
	"ASR_STATUS_UNKNOWN",
	"ASR_STATUS_INVALID_ARGUMENTS",
	"ASR_STATUS_DEADLINE_EXCEEDED",
	"ASR_STATUS_NOT_FOUND",
	"ASR_STATUS_ALREADY_EXISTS",
	"ASR_STATUS_PERMISSION_DENIED",
	"ASR_STATUS_UNAUTHENTICATED",
	"ASR_STATUS_RESOURCE_EXHAUSTED",
	"ASR_STATUS_FAILED_PRECONDITION",
	"ASR_STATUS_ABORTED",
	"ASR_STATUS_OUT_OF_RANGE",
	"ASR_STATUS_UNIMPLEMENTED",
	"ASR_STATUS_INTERNAL",
	"ASR_STATUS_UNAVAILABLE",
	"ASR_STATUS_DATA_LOSS",

	"ASR_STATUS_NOT_ENABLED",
	"ASR_STATUS_LOW_CONFIDENCE",
	"ASR_STATUS_INVALID_JSON",
}

for i, key in pairs(keys) do
	dict[key] = i - 1
end

local function tokenizeString(text, p) -- 1 equivalent call inferred from this helper
	local result = {}
	for match in string.gmatch(text, "([^" .. p .. "]+)") do
		table.insert(result, match)
	end
	return result
end

local function ConvertFontSizeEnumToInt(fontSize) -- 2 equivalent calls inferred from this helper
	local result = string.match(fontSize.Name, "%d+")
	return result and tostring(result) or 12
end

local function RayPlaneIntersection(data, vector, p)
	vector = vector.unit
	data = data.Unit

	local dot = vector:Dot(data.Direction)

	if dot == 0 then
		return nil
	end

	local vectorDot = vector:Dot(p - data.Origin)
	local ratio = vectorDot / dot

	if ratio < 0 then
		return nil
	end

	return data.Origin + data.Direction * ratio
end

function Clamp(p: number, len, textFieldCursorPosition): number
	return math.max(p, math.min(len, textFieldCursorPosition))
end

local function PointInGuiObject(guiObject, x, y): boolean -- 3 equivalent calls inferred from this helper
	local absolutePosition = guiObject.AbsolutePosition
	local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize
	return x >= absolutePosition.X and x <= position.X and y >= absolutePosition.Y and y <= position.Y
end

local function FindAncestorOfType(p, className)
	if not p then return nil end

	local parent = p.Parent
	if parent and parent:IsA(className) then
		return parent
	end

	return FindAncestorOfType(parent, className)
end

local function ExtendedInstance(value)
	local self = {}

	local class = {
		__index = function(self, key)
			return value[key]
		end,

		__newindex = function(self, key, value2)
			value[key] = value2
		end,
	}
	setmetatable(self, class)

	return self
end

local function CreateVRButton(button)
	local extendedInstance = ExtendedInstance(button)

	rawset(extendedInstance, "OnEnter", function(_) end)
	rawset(extendedInstance, "OnLeave", function(_) end)
	rawset(extendedInstance, "OnDown", function(_) end)
	rawset(extendedInstance, "OnUp", function(_) end)
	rawset(extendedInstance, "ContainsPoint", function(_, p, p2)
		return PointInGuiObject(button, p, p2) -- inferred equivalent call
	end)
	rawset(extendedInstance, "Update", function(_) end)

	return extendedInstance
end

local _imageLabel = Create("ImageLabel")(
	{
		Name = "SelectionRing",
		Size = UDim2.new(1, -6, 1, -6),
		Position = UDim2.new(0, 4, 0, 3),
		Image = "rbxasset://textures/ui/menu/buttonHover.png",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(47, 47, 47, 47),
		BackgroundTransparency = 1,
	}
)

local dict2 = {
	["<Speaker>"] = { Asset = "rbxasset://textures/ui/Keyboard/mic_icon.png", AspectRatio = 0.615 },
}

local function CreateKeyboardKey(extendedInstance, data, list)
	local y2 = data.width2 and data.height2 and data.x2 and data.y2

	local imageButton = Create("ImageButton")(
		{
			Name = list[1],
			Position = UDim2.new(data.x, 0, data.y, 0),
			Size = UDim2.new(data.width, 0, data.height, 0),
			BorderSizePixel = 0,
			Image = "",
			BackgroundTransparency = 1,
			ZIndex = 1,
		}
	)
	local textLabel = Create("TextLabel")(
		{
			Name = "KeyText",
			Text = list[#list],
			Position = UDim2.new(0, -10, 0, -10),
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.SourceSansBold,
			FontSize = Enum.FontSize.Size96,
			TextColor3 = white,
			BackgroundTransparency = 1,
			Selectable = true,
			ZIndex = 2,
			Parent = imageButton,
		}
	)
	local frame = Create("Frame")(
		{
			Name = "KeyBackground",
			Size = UDim2.new(1, -10, 1, -10),
			Position = UDim2.new(0, -5, 0, -5),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			Parent = imageButton,
		}
	)
	local imageLabel = Create("ImageLabel")(
		{
			Name = "SelectionObject",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png",
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(12, 12, 52, 52),
			BorderSizePixel = 0,
		}
	)
	imageButton.SelectionImageObject = Create("ImageLabel")({ Visible = false })

	local imageButton2
	local frame2, clone, frameClone
	if y2 then
		imageButton2 = Create("ImageButton")(
			{
				Name = "KeyBackground",
				Position = UDim2.new(data.x2 / data.width, -5, data.y2 / data.height, -5),
				Size = UDim2.new(data.width2 / data.width, 0, data.height2 / data.height, -10),
				BackgroundColor3 = color,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				SelectionImageObject = imageButton.SelectionImageObject,
				Parent = imageButton,
			}
		)
		if data.x2 <= 0 then
			textLabel.Size = imageButton2.Size - UDim2.new(0, 10, 0, 0)
			textLabel.Position = imageButton2.Position
			imageButton2.Size -= UDim2.new(1, 0, 0, 0)
		end

		frame2 = Create("Frame")(
			{
				Name = "SpecialSelectionObject",
				Size = UDim2.new(1, 0, 0.5, 0),
				Position = UDim2.new(0, 0, 0.5, 0),
				BackgroundTransparency = 1,
				ClipsDescendants = true, Create("ImageLabel")(
					{
						Name = "Borders",
						Position = UDim2.new(-1, 0, -1, 0),
						Size = UDim2.new(2, 0, 2, 0),
						BackgroundTransparency = 1,
						Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png",
						ImageTransparency = 0,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(12, 12, 52, 52),
					}
				),
			}
		)

		clone = frame2:Clone()
		clone.Size = UDim2.new(1, 0, 0.5, 5)
		clone.Position = UDim2.new(0, 0, 0, 0)
		clone.Borders.Size = UDim2.new(1, 0, 1, 30)
		clone.Borders.Position = UDim2.new(0, 0, 0, 0)

		frameClone = frame2:Clone()
		frameClone.Size = UDim2.new(1, 5, 1, 0)
		frameClone.Position = UDim2.new(0, 0, 0, 0)
		frameClone.Borders.Size = UDim2.new(1, 30, 1, 0)
		frameClone.Borders.Position = UDim2.new(0, 0, 0, 0)
	end

	local vrButton = CreateVRButton(imageButton)

	local flag = false
	local flag2 = false
	local flag3 = #list == 1
		and type(list[1]) == "string"
		and #list[1] == 1
		and string.byte(list[1]) >= 65
		and string.byte(list[1]) <= 122

	local imageLabel2
	if list[1] and dict2[list[1]] then
		textLabel.Visible = false
		imageLabel2 = Create("ImageLabel")(
			{
				Name = "KeyIcon",
				Size = UDim2.new(dict2[list[1]].AspectRatio, -20, 1, -20),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				BackgroundTransparency = 1,
				Image = dict2[list[1]].Asset,
				Parent = frame,
			}
		)
		local function onChanged(kind: string) -- 1 equivalent call inferred from this helper
			if kind == "AbsoluteSize" then
				imageLabel2.Position = UDim2.new(
					0.5,
					-imageLabel2.AbsoluteSize.X / 2,
					0.5,
					-imageLabel2.AbsoluteSize.Y / 2
				)
			end
		end
		imageLabel2.Changed:connect(onChanged)
		onChanged("AbsoluteSize") -- inferred equivalent call
	end

	local function onClicked()
		local v
		local currentKeyValue = vrButton:GetCurrentKeyValue()

		if currentKeyValue == "Shift" then
			extendedInstance:SetShift(not extendedInstance:GetShift())
		elseif currentKeyValue == "Caps" then
			extendedInstance:SetCaps(not extendedInstance:GetCaps())
		elseif currentKeyValue == "Enter" then
			extendedInstance:SubmitText(true, true)
		elseif currentKeyValue == "Delete" then
			extendedInstance:BackspaceAtCursor()
		elseif currentKeyValue == "123/sym" then
			extendedInstance:SetCurrentKeyset(2)
		elseif currentKeyValue == "abc" then
			extendedInstance:SetCurrentKeyset(1)
		elseif currentKeyValue == "<Speaker>" then
			extendedInstance:SetVoiceMode(true)
		elseif currentKeyValue == "Tab" then
			v = "\t"
		else
			v = currentKeyValue
		end

		if v ~= nil then
			extendedInstance:SubmitCharacter(v, flag3)
		end
	end

	local function setKeyColor(backgroundColor, keyColor) -- 6 equivalent calls inferred from this helper
		frame.BackgroundColor3 = backgroundColor
		if imageButton2 then
			imageButton2.BackgroundColor3 = backgroundColor
		end
		if y2 then
			frame2.Parent = keyColor and frame or nil
			clone.Parent = keyColor and frame or nil
			frameClone.Parent = keyColor and imageButton2 or nil
		else
			imageLabel.Parent = keyColor and frame or nil
		end
	end

	local function update()
		local currentKeyValue = vrButton:GetCurrentKeyValue()

		if flag2 then
			setKeyColor(color3) -- inferred equivalent call
		elseif flag then
			setKeyColor(color2, true) -- inferred equivalent call
		elseif currentKeyValue == "Caps" and extendedInstance:GetCaps() then
			setKeyColor(color4) -- inferred equivalent call
		elseif currentKeyValue == "Shift" and extendedInstance:GetShift() then
			setKeyColor(color4) -- inferred equivalent call
		elseif currentKeyValue == "abc" then
			setKeyColor(color4) -- inferred equivalent call
		else
			setKeyColor(color) -- inferred equivalent call
		end

		if imageLabel2 then
			imageLabel2.ImageTransparency = 0.5
		end

		textLabel.Text = vrButton:GetCurrentKeyValue()
	end

	local imageButtonSet = {}

	rawset(vrButton, "OnEnter", function(_)
		flag = true
		update()
	end)
	rawset(vrButton, "OnLeave", function(_)
		if not next(imageButtonSet) then
			flag = false
			flag2 = false
			update()
		end
	end)
	rawset(vrButton, "OnDown", function(_)
		flag2 = true
		update()

		onClicked()
	end)
	rawset(vrButton, "OnUp", function(_)
		flag2 = false
		update()
	end)
	rawset(vrButton, "GetCurrentKeyValue", function(_)
		local shift = extendedInstance:GetShift()
		local caps = extendedInstance:GetCaps()

		if flag3 then
			if caps and shift then
				return string.lower(list[#list])
			elseif caps or shift then
				return list[1]
			end
			return string.lower(list[#list])
		end

		if shift then
			return list[1]
		end

		return list[#list]
	end)
	rawset(vrButton, "ContainsPoint", function(_, p, p2)
		return PointInGuiObject(frame, p, p2) or imageButton2 and PointInGuiObject(imageButton2, p, p2) -- inferred equivalent call
	end)
	rawset(vrButton, "Update", function(_)
		update()
	end)
	rawset(vrButton, "GetInstance", function(_)
		return imageButton
	end)

	imageButton.MouseButton1Down:connect(function() vrButton:OnDown() end)
	imageButton.MouseButton1Up:connect(function() vrButton:OnUp() end)
	imageButton.SelectionGained:connect(function()
		imageButtonSet[imageButton] = true
		vrButton:OnEnter()
	end)
	imageButton.SelectionLost:connect(function()
		imageButtonSet[imageButton] = nil
		vrButton:OnLeave()
	end)

	if imageButton2 then
		imageButton2.MouseButton1Down:connect(function() vrButton:OnDown() end)
		imageButton2.MouseButton1Up:connect(function() vrButton:OnUp() end)
		imageButton2.SelectionGained:connect(function()
			imageButtonSet[imageButton2] = true
			vrButton:OnEnter()
		end)
		imageButton2.SelectionLost:connect(function()
			imageButtonSet[imageButton2] = nil
			vrButton:OnLeave()
		end)
	end

	update()

	return vrButton
end

local function CreateBaseVoiceState()
	local base = {}
	base.Name = "Base"

	function base:TransitionFrom() end
	function base:TransitionTo() end

	return base
end

local function CreateListeningVoiceState()
	local listening = CreateBaseVoiceState()

	listening.Name = "Listening"

	function listening:TransitionTo()
		pcall(function() SoundService:BeginRecording() end)
	end

	return listening
end

local function CreateProcessingVoiceState() -- 1 equivalent call inferred from this helper
	local processing = CreateBaseVoiceState()

	processing.Name = "Processing"

	local done = false
	local resultAsync

	function processing:TransitionTo()
		coroutine.wrap(function()
			pcall(function() resultAsync = SoundService:EndRecording() end)
			done = true
		end)()
	end

	function processing:GetResultAsync()
		while not done do
			wait()
		end
		return resultAsync
	end

	return processing
end

local function CreateWaitingVoiceState() -- 2 equivalent calls inferred from this helper
	local waiting = CreateBaseVoiceState()

	waiting.Name = "Waiting"

	return waiting
end

local byName = { Listening = { Processing = true }, Processing = { Waiting = true }, Waiting = { Listening = true } }

local class = {}

class.CurrentState = CreateWaitingVoiceState() -- inferred equivalent call

local bindableEvent = Instance.new("BindableEvent")

function class:TransitionState(currentState): boolean
	if byName[self.CurrentState.Name][currentState.Name] then
		self.CurrentState:TransitionFrom()
		self.CurrentState = currentState
		self.CurrentState:TransitionTo()
		bindableEvent:Fire(self.CurrentState)
		return true
	end
	return false
end

function class:GetCurrentState()
	return self.CurrentState
end

class.StateTransitionedEvent = bindableEvent.Event

local function ConstructKeyboardUI(items)
	local panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
	local keyboard = panel3D.Get("Keyboard")
	keyboard:SetVisible(false)

	local vrButtons = {}

	local frame = Create("Frame")(
		{
			Name = "VirtualKeyboard",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Active = true,
			Visible = false,
		}
	)
	local imageLabel = Create("ImageLabel")(
		{
			Name = "TextEntryBackground",
			Size = UDim2.new(0.5, 0, 0.125, 0),
			Position = UDim2.new(0.25, 0, 0, 0),
			Image = "",
			BackgroundTransparency = 0.5,
			BackgroundColor3 = Color3.new(31 / 255, 31 / 255, 31 / 255),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = frame,
		}
	)
	local frame2 = Create("Frame")(
		{
			Name = "TextfieldBackground",
			Position = UDim2.new(0, 2, 0, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.new(209 / 255, 216 / 255, 221 / 255),
			BorderSizePixel = 0,
			Visible = true,
			Parent = imageLabel,
		}
	)
	local textButton = Create("TextButton")(
		{
			Name = "TextEntryField",
			Text = "",
			Position = UDim2.new(0, 4, 0, 4),
			Size = UDim2.new(1, -8, 1, -8),
			Font = Enum.Font.SourceSans,
			FontSize = Enum.FontSize.Size60,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = frame2,
		}
	)
	local frame3 = Create("Frame")(
		{
			Name = "TextfieldCursor",
			Size = UDim2.new(0, 5, 0.9, 0),
			Position = UDim2.new(0, 0, 0.05, 0),
			BackgroundTransparency = 0,
			BackgroundColor3 = color4,
			BorderSizePixel = 0,
			Visible = true,
			ZIndex = 2,
			Parent = textButton,
		}
	)
	local imageButton = Create("ImageButton")(
		{
			Name = "CloseButton",
			Size = UDim2.new(0.075, -10, 0.198, -10),
			Position = UDim2.new(0, -5, 0, -35),
			Image = "rbxasset://textures/ui/Keyboard/close_button_background.png",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Parent = frame,
		}
	)
	imageButton.SelectionImageObject = Create("ImageLabel")(
		{
			Name = "Selection",
			Size = UDim2.new(0.9, 0, 0.9, 0),
			Position = UDim2.new(0.05, 0, 0.05, 0),
			Image = "rbxasset://textures/ui/Keyboard/close_button_selection.png",
			BackgroundTransparency = 1,
		}
	)
	Create("ImageLabel")(
		{
			Name = "Icon",
			Size = UDim2.new(0.5, 0, 0.5, 0),
			Position = UDim2.new(0.25, 0, 0.25, 0),
			Image = "rbxasset://textures/ui/Keyboard/close_button_icon.png",
			BackgroundTransparency = 1,
			Parent = imageButton,
		}
	)
	local vrButton = CreateVRButton(imageButton)
	table.insert(vrButtons, vrButton)

	local frame4 = Create("Frame")(
		{
			Name = "VoiceRecognitionContainer",
			Size = UDim2.new(1, 0, 0.85, 0),
			Position = UDim2.new(0, 0, 0.15, 0),
			BackgroundTransparency = 1,
			Active = true,
			Visible = false,
			Parent = frame,
		}
	)
	local frame5 = Create("Frame")(
		{
			Name = "voiceRecognitionBackground1",
			Size = UDim2.new(1, 0, 0.75, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			Active = true,
			Parent = frame4,
		}
	)
	local clone = frame5:Clone()
	clone.Size = UDim2.new(0.8, 0, 0.25, 0)
	clone.Position = UDim2.new(0, 0, 0.75, 0)
	clone.Parent = frame4

	local vrButton2 = CreateVRButton(Create("TextButton")(
		{
			Name = "DoneButton",
			Size = UDim2.new(0.2, -5, 0.25, -5),
			Position = UDim2.new(0.8, 5, 0.75, 5),
			Text = "Done",
			BackgroundColor3 = color4,
			Font = Enum.Font.SourceSansBold,
			FontSize = Enum.FontSize.Size96,
			TextColor3 = white,
			BackgroundTransparency = 0,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Parent = frame4,
		}
	))
	table.insert(vrButtons, vrButton2)

	local textLabel = Create("TextLabel")(
		{
			Name = "VoiceProcessingStatus",
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0.5, 0, 0.33, 0),
			Text = "",
			Font = Enum.Font.SourceSansBold,
			FontSize = Enum.FontSize.Size96,
			TextColor3 = white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = frame4,
		}
	)
	local function CreateVoiceVisualizerWidget()
		local voiceVisualizerWidget = {}

		local frames = {}

		local frame = Create("Frame")(
			{
				Name = "VoiceVisualizerContainer",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}
		)
		voiceVisualizerWidget.Container = frame

		for i = 1, 50 do
			local frame6 = Create("Frame")(
				{
					Name = "Bar",
					Size = UDim2.new(0.02, -4, 1, 0),
					Position = UDim2.new(i / 50, 0, 0, 0),
					BackgroundTransparency = 0,
					BackgroundColor3 = white,
					Parent = frame,
				}
			)
			table.insert(frames, frame6)
		end

		function voiceVisualizerWidget:StartAnimation()
			RunService:UnbindFromRenderStep("VoiceVisualizerWidget")
			RunService:BindToRenderStep("VoiceVisualizerWidget", Enum.RenderPriority.First.Value, function()
				for i, frame in pairs(frames) do
					local yScale = math.abs(math.sin(tick() * 2.5 + i * 0.5026548245743669))
						+ math.abs(math.cos(tick() * 2.5 + i * 0.5026548245743669))
					yScale = (yScale / 2 - 0.3) * (10 / 7)
					frame.Size = UDim2.new(0.02, -4, yScale, 0)
					frame.Position = UDim2.new(i / 50, 0, (1 - yScale) / 2, 0)
				end
			end)
		end

		function voiceVisualizerWidget:StopAnimation()
			RunService:UnbindFromRenderStep("VoiceVisualizerWidget")
		end

		return voiceVisualizerWidget
	end

	local voiceVisualizerWidget = CreateVoiceVisualizerWidget()
	voiceVisualizerWidget.Container.Parent = frame4
	voiceVisualizerWidget.Container.Size = UDim2.new(0.5, 0, 0.4, 0)
	voiceVisualizerWidget.Container.Position = UDim2.new(0.25, 0, 0.4, 0)

	local extendedInstance = ExtendedInstance(frame)

	local currentGui
	local list = {}

	local v = false
	local v2 = false

	local v3 = 0

	local bindableEvent = Instance.new("BindableEvent")
	local bindableEvent2 = Instance.new("BindableEvent")
	local debounce = false

	local function SetTextFieldCursorPosition(textFieldCursorPosition)
		v3 = Clamp(0, #textButton.Text, textFieldCursorPosition)
		if not textButton.TextFits then
			v3 = #textButton.Text
		end

		local textSize = TextService:GetTextSize(
			string.sub(textButton.Text, 1, v3),
			ConvertFontSizeEnumToInt(textButton.FontSize), -- inferred equivalent call
			textButton.Font,
			textButton.AbsoluteSize
		)
		frame3.Position = UDim2.new(0, textSize.x, frame3.Position.Y.Scale, frame3.Position.Y.Offset)
	end

	local function UpdateTextEntryFieldText(textFromInput) -- 3 equivalent calls inferred from this helper
		textButton:SetTextFromInput(textFromInput)
		SetTextFieldCursorPosition(v3)
	end

	local lastText = ""
	local function getBufferText() -- 3 equivalent calls inferred from this helper
		if currentGui and currentGui.TextBox then
			return currentGui.TextBox.Text
		end
		return lastText
	end
	local function setBufferText(text) -- 5 equivalent calls inferred from this helper
		if currentGui and currentGui.TextBox then
			currentGui.TextBox.Text = text
		elseif lastText ~= text then
			lastText = text
			UpdateTextEntryFieldText(lastText) -- inferred equivalent call
		end
	end

	local function calculateTextCursorPosition(x, y)
		x -= textButton.AbsolutePosition.x
		local _ = y - textButton.AbsolutePosition.y

		for i = 1, #textButton.Text do
			local textSize = TextService:GetTextSize(
				string.sub(textButton.Text, 1, i),
				ConvertFontSizeEnumToInt(textButton.FontSize), -- inferred equivalent call
				textButton.Font,
				textButton.AbsoluteSize
			)
			if x < textSize.x then
				return i - 1
			end
		end

		return #textButton.Text
	end

	local lastKey

	rawset(extendedInstance, "OpenedEvent", bindableEvent.Event)
	rawset(extendedInstance, "ClosedEvent", bindableEvent2.Event)

	rawset(extendedInstance, "GetCurrentKeyset", function(_)
		return list[lastKey]
	end)

	rawset(extendedInstance, "SetCurrentKeyset", function(_, key)
		if key ~= lastKey and list[key] ~= nil then
			if list[lastKey] and list[lastKey].container then
				list[lastKey].container.Visible = false
			end

			lastKey = key

			if list[lastKey] and list[lastKey].container then
				list[lastKey].container.Visible = true
			end
		end
	end)

	rawset(extendedInstance, "SetVoiceMode", function(object, visible)
		-- never runs, left out: .Name = .., .TransitionTo = .., :TransitionState(..)
		visible = false

		local currentKeyset = object:GetCurrentKeyset()
		if currentKeyset and currentKeyset.container then
			currentKeyset.container.Visible = not visible
		end

		frame4.Visible = visible
	end)

	rawset(extendedInstance, "GetCaps", function(_)
		return v
	end)

	rawset(extendedInstance, "SetCaps", function(object, p)
		v = p
		for _, key in pairs(object:GetCurrentKeyset().keys) do
			key:Update()
		end
	end)

	rawset(extendedInstance, "GetShift", function(_)
		return v2
	end)

	rawset(extendedInstance, "SetShift", function(object, p)
		v2 = p
		for _, key in pairs(object:GetCurrentKeyset().keys) do
			key:Update()
		end
	end)

	local flag = false

	local changedConnection
	local focusLostConnection
	local eventConnection

	local function disconnectKeyboardEvents() -- 2 equivalent calls inferred from this helper
		if changedConnection then changedConnection:disconnect() end
		changedConnection = nil
		if focusLostConnection then focusLostConnection:disconnect() end
		focusLostConnection = nil
		if eventConnection then eventConnection:disconnect() end
		eventConnection = nil
	end

	rawset(extendedInstance, "Open", function(object, gui)
		if debounce then return end
		debounce = true

		currentGui = gui

		object:SetCurrentKeyset(1)
		object:SetVoiceMode(false)
		frame.Visible = true

		keyboard:ResizeStuds(5.9, 2.25, 320)

		local cframe = CFrame.new()
		disconnectKeyboardEvents() -- inferred equivalent call

		if gui.TextBox then
			changedConnection = gui.TextBox.Changed:connect(function(kind)
				if kind == "Text" then
					UpdateTextEntryFieldText(gui.TextBox.Text) -- inferred equivalent call
				end
			end)
			focusLostConnection = gui.TextBox.FocusLost:connect(function(enterPressed)
				if not flag then
					object:Close(enterPressed)
				end
			end)
			if gui.TextBox.ClearTextOnFocus then
				setBufferText("") -- inferred equivalent call
			else
				UpdateTextEntryFieldText(gui.TextBox.Text) -- inferred equivalent call
			end

			local containerOf = panel3D.FindContainerOf(gui.TextBox)
			if containerOf then
				eventConnection = panel3D.OnPanelClosed.Event:connect(function(name)
					if name == containerOf.name then
						object:Close(false)
					end
				end)

				local position = gui.TextBox.AbsolutePosition + Vector2.new(0.5, 1) * gui.TextBox.AbsoluteSize
				local cframeInCameraSpace = containerOf:GetCFrameInCameraSpace()
				cframe = cframeInCameraSpace
					* CFrame.new(containerOf:GetGuiPositionInPanelSpace(position))
					* CFrame.new(0, -keyboard.height * 0.65, 0.5)
					* CFrame.Angles(math.rad(-22.5), 0, 0)
			else
				local headLookXZ = panel3D.GetHeadLookXZ(true)
				cframe = headLookXZ * CFrame.Angles(math.rad(22.5), 0, 0) * CFrame.new(0, -1, -5)
			end
		else
			setBufferText("") -- inferred equivalent call
		end

		ContextActionService:BindCoreAction(
			"VirtualKeyboardControllerInput",
			function(_, userInputState, input)
				if userInputState == Enum.UserInputState.End then
					if input.KeyCode == Enum.KeyCode.ButtonL1 then
						SetTextFieldCursorPosition(v3 - 1)
					elseif input.KeyCode == Enum.KeyCode.ButtonR1 then
						SetTextFieldCursorPosition(v3 + 1)
					elseif input.KeyCode == Enum.KeyCode.ButtonX then
						object:BackspaceAtCursor()
					elseif input.KeyCode == Enum.KeyCode.ButtonY then
						object:SubmitCharacter(" ", false)
					elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
						if lastKey then
							object:SetCurrentKeyset(lastKey % #list + 1)
						end
					elseif input.KeyCode == Enum.KeyCode.ButtonL3 then
						object:SetCaps(not object:GetCaps())
					elseif input.KeyCode == Enum.KeyCode.ButtonB then
						object:Close(false)
					end
				end
			end,
			false,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonR1,
			Enum.KeyCode.ButtonL2,
			Enum.KeyCode.ButtonL3,
			Enum.KeyCode.ButtonX,
			Enum.KeyCode.ButtonY,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.ButtonB
		)

		object.Parent = keyboard:GetGUI()

		keyboard:SetType(panel3D.Type.Fixed, { CFrame = cframe })
		keyboard:SetCanFade(false)
		keyboard:SetVisible(true, true)
		keyboard:ForceShowUntilLookedAt()

		function keyboard:OnUpdate() end

		bindableEvent:Fire()
	end)

	rawset(extendedInstance, "Close", function(object, p)
		p = p == true

		if not debounce then return end
		debounce = false
		disconnectKeyboardEvents() -- inferred equivalent call

		ContextActionService:UnbindCoreAction("VirtualKeyboardControllerInput")

		keyboard:OnMouseLeave()
		keyboard:SetVisible(false, true)
		frame.Visible = false

		panel3D.Get("Topbar3D"):SetVisible(true)

		object:SubmitText(p, false)
		bindableEvent2:Fire()
	end)

	rawset(extendedInstance, "SubmitText", function(_, p, flag2)
		local textBox = currentGui and currentGui.TextBox
		if textBox then
			if p then
				textBox.Text = getBufferText() -- inferred equivalent call
			end

			local containerOf = panel3D.FindContainerOf(textBox)
			local v = flag2 and containerOf and containerOf.linkedTo == keyboard

			if v then
				flag = true
			end

			textBox:ReleaseFocus(p)

			if v then
				textBox:CaptureFocus()
				flag = false
			end
		end
	end)

	rawset(extendedInstance, "GetCurrentOptions", function(_)
		return currentGui
	end)

	rawset(extendedInstance, "BackspaceAtCursor", function(_)
		if v3 >= 1 then
			local bufferText = getBufferText() -- inferred equivalent call
			local text = string.sub(bufferText, 1, v3 - 1) .. string.sub(bufferText, v3 + 1, #bufferText)
			local textFieldCursorPosition = v3 - 1
			setBufferText(text) -- inferred equivalent call

			SetTextFieldCursorPosition(textFieldCursorPosition)
		end
	end)

	rawset(extendedInstance, "SubmitCharacter", function(object, list, flag)
		local bufferText = getBufferText() -- inferred equivalent call
		local text = string.sub(bufferText, 1, v3) .. list .. string.sub(bufferText, v3 + 1, #bufferText)
		setBufferText(text) -- inferred equivalent call

		SetTextFieldCursorPosition(v3 + #list)

		if flag and object:GetShift() then
			object:SetShift(false)
		end
	end)

	for _, item in pairs(items) do
		local keys = {}
		local frame6 = Create("Frame")(
			{
				Name = "KeyboardSizeConstrainer",
				Size = UDim2.new(1, 0, 1, -20),
				Position = UDim2.new(0, 0, 0, 20),
				BackgroundTransparency = 1,
				Parent = frame,
			}
		)
		local maxValue = 0
		local maxValue2 = 0
		local y = 0
		for _, v4 in pairs(item) do
			local x = 0
			local w = 1
			local h = 1
			local w2, h2, x2, y2
			for _, v5 in pairs(v4) do
				if type(v5) == "table" then
					if v5.w then w = v5.w end
					if v5.h then h = v5.h end
					if v5.x then x += v5.x end
					if v5.y then y += v5.y end
					if v5.x2 then x2 = v5.x2 end
					if v5.y2 then y2 = v5.y2 end
					if v5.w2 then w2 = v5.w2 end
					if v5.h2 then h2 = v5.h2 end
				elseif type(v5) == "string" then
					if v5 == "" then
						v5 = " "
					end

					local keyboardKey = CreateKeyboardKey(
						extendedInstance,
						{ x = x, y = y, width = w, height = h, x2 = x2, y2 = y2, width2 = w2, height2 = h2 },
						tokenizeString(v5, "\n") -- inferred equivalent call
					)
					table.insert(keys, keyboardKey)

					x += w
					maxValue = math.max(maxValue, x)
					maxValue2 = math.max(maxValue2, y + h)

					w = 1
					h = 1
					w2 = nil
					h2 = nil
					x2 = nil
					y2 = nil
				end
			end
			y += 1
		end

		for _, key in pairs(keys) do
			key.Position = UDim2.new(key.Position.X.Scale / maxValue, 0, key.Position.Y.Scale / maxValue2, 0)
			key.Size = UDim2.new(key.Size.X.Scale / maxValue, 0, key.Size.Y.Scale / maxValue2, 0)
			key.Parent = frame6
		end

		frame6.SizeConstraint = Enum.SizeConstraint.RelativeXX
		frame6.Size = UDim2.new(1, 0, -maxValue2 / maxValue, 0)
		frame6.Position = UDim2.new(0, 0, 1, 0)
		frame6.Visible = false

		table.insert(list, { keys = keys, container = frame6 })
	end
	extendedInstance:SetCurrentKeyset(1)

	textButton.MouseButton1Click:connect(function()
		SetTextFieldCursorPosition(calculateTextCursorPosition(keyboard.lookAtPixel.X, keyboard.lookAtPixel.Y))
	end)

	vrButton.MouseButton1Click:connect(function()
		extendedInstance:Close(false)
	end)

	vrButton2.MouseButton1Click:connect(function()
		if class:GetCurrentState().Name == "Listening" then
			class:TransitionState(CreateProcessingVoiceState()) -- inferred equivalent call
		end
	end)

	local function onVoiceProcessingStateChanged(currentState)
		if currentState.Name == "Listening" then
			textLabel.Text = "Listening..."
		elseif currentState.Name == "Processing" then
			textLabel.Text = "Processing..."
		elseif currentState.Name == "Waiting" then
			textLabel.Text = "Done"
		end

		if currentState.Name == "Processing" then
			coroutine.wrap(function()
				voiceVisualizerWidget:StopAnimation()
				local resultAsync = currentState:GetResultAsync()
				if resultAsync and resultAsync.Status == dict.ASR_STATUS_OK then
					setBufferText(resultAsync.Response) -- inferred equivalent call
				else
					textLabel.Text = "An error occurred, please try again."
					wait(2)
				end
				class:TransitionState(CreateWaitingVoiceState()) -- inferred equivalent call
			end)()
		elseif currentState.Name == "Listening" then
			voiceVisualizerWidget:StartAnimation()
		elseif currentState.Name == "Waiting" then
			extendedInstance:SetVoiceMode(false)
		end
	end
	class.StateTransitionedEvent:connect(onVoiceProcessingStateChanged)
	onVoiceProcessingStateChanged(class:GetCurrentState())

	return extendedInstance
end

local keyboard
local function GetKeyboard() -- 2 equivalent calls inferred from this helper
	if keyboard == nil then
		keyboard = ConstructKeyboardUI({ decoded, httpServiceDecoded })
	end
	return keyboard
end

local VirtualKeyboard = {}

function VirtualKeyboard:CreateVirtualKeyboardOptions(textBox)
	return { TextBox = textBox }
end

function VirtualKeyboard:ShowVirtualKeyboard(_) end

function VirtualKeyboard:CloseVirtualKeyboard() end

VirtualKeyboard.OpenedEvent = GetKeyboard().OpenedEvent -- inferred equivalent call
VirtualKeyboard.ClosedEvent = GetKeyboard().ClosedEvent -- inferred equivalent call

-- Functions the bytecode holds but nothing creates:
do
	local v -- captured from code that is gone
	local function unused(p)
		v:ShowVirtualKeyboard(v:CreateVirtualKeyboardOptions(p))
	end
end

return VirtualKeyboard