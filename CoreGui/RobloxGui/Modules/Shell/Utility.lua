local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local PlatformService
pcall(function() PlatformService = game:GetService("PlatformService") end)

local Utility = {}

function Utility.IsFinite(value): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

function Utility.FindAncestorOfType(p, className)
	local parent = p and p.Parent
	if parent then
		if parent:IsA(className) then
			return parent
		end
		return Utility.FindAncestorOfType(parent, className)
	end

	return nil
end

function Utility.CalculateRelativeDimensions(p, p2, vector, _): UDim2
	local screenResolution = GuiService:GetScreenResolution()
	local ancestorOfType = Utility.FindAncestorOfType(p, "SurfaceGui")
	if ancestorOfType then
		screenResolution = ancestorOfType.CanvasSize
	end
	local vector_2 = p2 / vector
	if vector.y > 0 and screenResolution.y > 0 then
		local ratio = vector.x / vector.y
		local ratio2 = screenResolution.x / screenResolution.y
		vector_2 *= ratio / ratio2
		local parent = p.Parent
		if parent then
			local ratio3 = parent.AbsoluteSize / screenResolution
			local vector_3 = 1 / ratio3
			if Utility.IsFinite(vector_3.x) and Utility.IsFinite(vector_3.y) then
				return UDim2.new(vector_3.x * vector_2.x, 0, vector_3.y * vector_2.y, 0)
			end
		end
	end
	return UDim2.new(vector_2.x, 0, vector_2.y, 0)
end

Utility.Enum = {
	Anchor = {
		TopLeft = 1,
		TopMiddle = 2,
		TopRight = 3,
		CenterLeft = 4,
		Center = 5,
		CenterRight = 6,
		BottomLeft = 7,
		BottomMiddle = 8,
		BottomRight = 9,
	},
}

function Utility.CalculateFit(guiObject, p): UDim2
	local absoluteSize = guiObject.AbsoluteSize
	local vector = absoluteSize / p
	local vector_2 = p * math.min(vector.X, vector.Y)

	return UDim2.new(0, vector_2.X, 0, vector_2.Y)
end

function Utility.CalculateFill(guiObject, p): UDim2
	local absoluteSize = guiObject.AbsoluteSize
	local vector = absoluteSize / p
	local vector_2 = p * math.max(vector.X, vector.Y)

	return UDim2.new(0, vector_2.X, 0, vector_2.Y)
end

local dict = {}

local function getActiveTween(key, key2) -- 6 equivalent calls inferred from this helper
	return dict[key] and dict[key][key2]
end

local function setActiveTween(key, key2, value) -- 4 equivalent calls inferred from this helper
	if not dict[key] then
		dict[key] = {}
	end
	dict[key][key2] = value
end

function Utility.Linear(t, start, change, duration)
	if t >= duration then return start + change end

	return change * t / duration + start
end

function Utility.EaseOutQuad(t, start, change, duration)
	if t >= duration then return start + change end

	t /= duration
	return -change * t * (t - 2) + start
end

function Utility.EaseInOutQuad(t, start, change, duration)
	if t >= duration then return start + change end

	t /= duration / 2
	if t < 1 then return change / 2 * t * t + start end
	t -= 1
	return -change / 2 * (t * (t - 2) - 1) + start
end

function Utility.SCurveUDim2(p, p2, vector, p3)
	if p >= p3 then return p2 + vector end
	p /= p3
	if p < 0 then p = 0 end
	if p > 1 then p = 1 end
	local difference = 3 * p * p - 2 * p * p * p
	return UDim2.new(
		difference * vector.X.Scale,
		difference * vector.X.Offset,
		difference * vector.Y.Scale,
		difference * vector.Y.Offset
	) + p2
end
function Utility.SCurveVector2(p, vector, vector_2, p2)
	if p >= p2 then return vector + vector_2 end
	p /= p2
	if p < 0 then p = 0 end
	if p > 1 then p = 1 end
	local difference = 3 * p * p - 2 * p * p * p
	return Vector2.new(
		difference * vector_2.X,
		difference * vector_2.Y
	) + vector
end
function Utility.PropertyTweener(self, key, p, value, p2, callback, p3, callback2)
	callback = callback or Utility.Linear
	p3 = p3 or false

	local v = {}
	v.StartTime = tick()
	v.EndTime = v.StartTime + p2
	v.Cancelled = false

	local isFinished = false
	local clamped = 0

	local function setValue(value) -- 3 equivalent calls inferred from this helper
		if self then
			self[key] = value
		end
	end

	local function finalize()
		setValue(callback(1, p, value - p, 1)) -- inferred equivalent call
		isFinished = true
		clamped = 1

		if getActiveTween(key, self) == v then -- inferred equivalent call
			setActiveTween(key, self) -- inferred equivalent call
		end

		if callback2 then
			callback2()
		end
	end

	if p3 or not getActiveTween(key, self) then -- inferred equivalent call
		if getActiveTween(key, self) then -- inferred equivalent call
			getActiveTween(key, self):Cancel() -- inferred equivalent call
		end
		setActiveTween(key, self, v) -- inferred equivalent call

		setValue(callback(0, p, value - p, p2)) -- inferred equivalent call
		spawn(function()
			local lastTime = tick()
			while lastTime < v.EndTime and self and not v.Cancelled do
				setValue(callback(lastTime - v.StartTime, p, value - p, p2)) -- inferred equivalent call
				clamped = Utility.Clamp(0, 1, (lastTime - v.StartTime) / p2)
				RunService.RenderStepped:wait()
				lastTime = tick()
			end
			if v.Cancelled == false and self then
				finalize()
			end

			if getActiveTween(key, self) == v then -- inferred equivalent call
				setActiveTween(key, self) -- inferred equivalent call
			end
		end)
	else
		isFinished = true
	end

	function v:GetFinal()
		return value
	end

	function v:GetPercentComplete()
		return clamped
	end

	function v:IsFinished()
		return isFinished
	end

	function v:Finish()
		if not isFinished then
			self:Cancel()
			finalize()
		end
	end

	function v.Cancel(_)
		v.Cancelled = true
		isFinished = true
		if getActiveTween(key, self) == v then -- inferred equivalent call
			setActiveTween(key, self) -- inferred equivalent call
		end
	end

	return v
end

function Utility.CancelTweens(self)
	for k, item in pairs(self) do
		item:Finish()
		self[k] = nil
	end
end

function Utility.Signal()
	local functions = {}

	local bindableEvent = Instance.new("BindableEvent")

	local args
	local last

	function functions:fire(...)
		args = { ... }
		last = select("#", ...)
		bindableEvent:Fire()
	end

	function functions:connect(callback)
		if not callback then error("connect(nil)", 2) end
		return bindableEvent.Event:connect(function()
			callback(unpack(args, 1, last))
		end)
	end

	function functions:wait()
		bindableEvent.Event:wait()
		assert(args, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
		return unpack(args, 1, last)
	end

	return functions
end

function Utility.DisconnectEvent(object)
	if object then
		object:disconnect()
	end
	return nil
end

function Utility.DisconnectEvents(items)
	if items and type(items) == "table" then
		for _, item in pairs(items) do
			item:disconnect()
		end
	end
end

function Utility.Clamp(p: number, p2: number, p3: number): number
	return math.max(p, math.min(p2, p3))
end

function Utility.ClampVector2(vector, vector_2, vector_3): Vector2
	return Vector2.new(Utility.Clamp(vector.x, vector_2.x, vector_3.x), Utility.Clamp(vector.y, vector_2.y, vector_3.y))
end

function Utility.TweenPositionOrSet(self, ...)
	if self:IsDescendantOf(game) then
		self:TweenPositionInternal(...)
	else
		self.Position = select(1, ...)
	end
end

function Utility.ClampCanvasPosition(scrollingFrame, vector): Vector2
	local vector_2 = scrollingFrame.Parent and scrollingFrame.Parent.AbsoluteSize or Vector2.new(0, 0)
	local vector2 = Vector2.new(
		scrollingFrame.CanvasSize.X.Scale * vector_2.X + scrollingFrame.CanvasSize.X.Offset,
		scrollingFrame.CanvasSize.Y.Scale * vector_2.Y + scrollingFrame.CanvasSize.Y.Offset
	)
	local clamped = Utility.Clamp(0, vector2.X - scrollingFrame.AbsoluteWindowSize.X, vector.X)
	local clamped2 = Utility.Clamp(0, vector2.Y - scrollingFrame.AbsoluteWindowSize.Y, vector.Y)

	return Vector2.new(clamped, clamped2)
end

function Utility.Round(number, value: number?)
	value = value or 1
	return math.floor((number + value / 2) / value) * value
end

function Utility.ChompString(p): (string, number)
	return tostring(p):gsub("^%s+", ""):gsub("%s+$", "")
end

function Utility.SpaceNormalizeString(p): (string, number)
	return tostring(p):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end

local function getDelimiterByLocale()
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	robloxLocaleId = robloxLocaleId:lower()

	local dict = {
		["en-us"] = ",",
		["zh-hk"] = "",
		["zh-tw"] = "",
		["nb-no"] = " ",
		["es-es"] = " ",
		["nl-nl"] = ".",
		["it-it"] = ".",
		["tr-tr"] = ".",
		["ru-ru"] = " ",
		["fi-fi"] = " ",
		["da-dk"] = ".",
		["de-de"] = ".",
		["fr-fr"] = " ",
		["pt-br"] = ".",
		["pt-pt"] = ".",
		["pl-pl"] = " ",
		["sv-se"] = " ",
	}

	if dict[robloxLocaleId] then
		return dict[robloxLocaleId]
	end

	return ","
end

function Utility.FormatNumberString(p)
	local delimiter = getDelimiterByLocale()

	local text = Utility.ChompString(p)
	local replacement = string.format("%%1%s%%2", delimiter)

	repeat
		local count
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", replacement)
	until count == 0

	return text
end

function Utility.PrettyPrint(value)
	if type(value) == "table" then
		local text = "{"
		for k, value2 in pairs(value) do
			text = text == "{" and text or text .. ", "
			if type(k) == "string" then
				text ..= k .. " = "
			elseif type(k) ~= "number" then
				text ..= "[" .. k .. "] = "
			end
			text ..= Utility.PrettyPrint(value2)
		end
		return text .. "}"
	elseif type(value) == "string" then
		return "'" .. value .. "'"
	end
	return tostring(value)
end

local function SCurveTranform(sCurveSpace, value: number?, value2: number?) -- 1 equivalent call inferred from this helper
	value = value or 0.35
	value2 = value2 or 0.8
	sCurveSpace = Utility.Clamp(-1, 1, sCurveSpace)
	if sCurveSpace >= 0 then
		return value * sCurveSpace / (value - sCurveSpace + 1)
	end
	return -(value2 * -sCurveSpace / (value2 + sCurveSpace + 1))
end

local function toSCurveSpace(value: number, value2: number?) -- 1 equivalent call inferred from this helper
	value2 = value2 or 0.1
	return (1 + value2) * (math.abs(value) * 2 - 1) - value2
end

local function fromSCurveSpace(sCurveTranform) -- 1 equivalent call inferred from this helper
	return sCurveTranform / 2 + 0.5
end

function Utility.GamepadLinearToCurve(vector, value, _, _): Vector2
	local function onAxis(y) -- 1 equivalent call inferred from this helper
		local sign = if y < 0 then -1 else 1

		local result = fromSCurveSpace(SCurveTranform(toSCurveSpace(math.abs(y), value))) -- inferred equivalent call
		return Utility.Clamp(-1, 1, result * sign)
	end
	return Vector2.new(onAxis(vector.x), onAxis(vector.y)) -- inferred equivalent call
end

function Utility.IsFastFlagEnabled(p)
	local success, result = pcall(function()
		return settings():GetFFlag(p)
	end)

	return success and result
end

function Utility.GetFastVariable(p)
	local success, result = pcall(function()
		return settings():GetFVariable(p)
	end)

	return success and result
end

local function getLocalPlayer() -- 1 equivalent call inferred from this helper
	while Players.LocalPlayer == nil do
		wait()
	end
	return Players.LocalPlayer
end

function Utility.IsFeatureNonZero(value): boolean
	return (tonumber(Utility.GetFastVariable(value)) or 0) ~= 0
end

function Utility.IsFeatureRolledOut(p): boolean
	return getLocalPlayer().UserId % 100 < (tonumber(Utility.GetFastVariable(p)) or 0) -- inferred equivalent call
end

function Utility.ExponentialRepeat(callback, callback2, value: number?)
	value = value or 6
	local count = 1

	while value >= count and callback() do
		local result = callback2()
		if result then return end
		wait(count ^ 2)
		count += 1
	end
end

function Utility.SplitString(text, p)
	local result = {}
	if text and p then
		for match in string.gmatch(text, "([^" .. p .. "]+)") do
			table.insert(result, match)
		end
	end
	return result
end

local function findAssetsHelper(instance, assetsInModel, value)
	if not instance then return end

	if instance:IsA("CharacterMesh") then
		if instance.MeshId > 0 then
			table.insert(assetsInModel, value .. tostring(instance.MeshId))
		end
		if instance.BaseTextureId > 0 then
			table.insert(assetsInModel, value .. tostring(instance.BaseTextureId))
		end
		if instance.OverlayTextureId > 0 then
			table.insert(assetsInModel, value .. tostring(instance.OverlayTextureId))
		end
	elseif instance:IsA("FileMesh") then
		table.insert(assetsInModel, instance.MeshId)
		table.insert(assetsInModel, instance.TextureId)
	elseif instance:IsA("Decal") then
		table.insert(assetsInModel, instance.Texture)
	elseif instance:IsA("Pants") then
		table.insert(assetsInModel, instance.PantsTemplate)
	elseif instance:IsA("Shirt") then
		table.insert(assetsInModel, instance.ShirtTemplate)
	end

	for _, child in pairs(instance:GetChildren()) do
		findAssetsHelper(child, assetsInModel, value)
	end
end
function Utility.FindAssetsInModel(instance, value: string?)
	value = value or "https://assetgame.roblox.com/asset/?id="
	local assetsInModel = {}
	findAssetsHelper(instance, assetsInModel, value)
	return assetsInModel
end

function Utility.ConvertFontSizeEnumToInt(value)
	local name = value.Name

	local fontSizeEnumToInt = string.match(name, "%d+")
	return fontSizeEnumToInt or 10
end

function Utility.Upper(text)
	if PlatformService then
		return PlatformService:Upper(text)
	end
	return string.upper(text)
end

function Utility.SetSelectedCoreObject(selectedCoreObject)
	GuiService.SelectedCoreObject = selectedCoreObject
end

function Utility.AddSelectionParent(a, b)
	GuiService:AddSelectionParent(a, b)
end

function Utility.RemoveSelectionGroup(p)
	GuiService:RemoveSelectionGroup(p)
end

function Utility.GetTextBounds(guiObject)
	local flag = false
	local v
	if guiObject then
		if guiObject.TextFits then
			v = guiObject.TextBounds
			flag = true
		elseif not guiObject.TextWrapped then
			v = TextService:GetTextSize(guiObject.Text, guiObject.TextSize, guiObject.Font, Vector2.new(0, 0))
			flag = true
		end
	end

	return flag, v
end

function Utility.ResizeButtonWithText(p, guiObject, p2, p3)
	local flag = false
	local textBounds, vector = Utility.GetTextBounds(guiObject)
	if textBounds and p.Size.X.Scale == 0 and p.Size.Y.Scale == 0 then
		local vector2 = Vector2.new(p.Size.X.Offset, p.Size.Y.Offset)
		local xOffset, yOffset = vector2.X, vector2.Y
		if p2 and vector2.X < vector.X + p2 * 2 then
			xOffset = vector.X + p2 * 2
			flag = true
		end
		if p3 and vector2.Y < vector.Y + p3 * 2 then
			yOffset = vector.Y + p3 * 2
			flag = true
		end

		if flag then
			p.Size = UDim2.new(0, xOffset, 0, yOffset)
		end
	end

	return flag
end

function Utility.ResizeButtonWithDynamicText(p, guiObject, texts, p2, p3)
	local resizeButtonWithText = Utility.ResizeButtonWithText(p, guiObject, p2, p3) or false
	local text = guiObject.Text
	if texts and #texts > 0 then
		for i = 1, #texts do
			guiObject.Text = texts[i]
			resizeButtonWithText = Utility.ResizeButtonWithText(p, guiObject, p2, p3) or resizeButtonWithText
		end
	end

	guiObject.Text = text
	return resizeButtonWithText
end

return Utility