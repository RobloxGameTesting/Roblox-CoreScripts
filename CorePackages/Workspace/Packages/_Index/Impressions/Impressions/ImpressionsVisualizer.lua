local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent

local Cryo = require(parent.Cryo)
local Constants = require(script.Parent.Constants)

local defineFastFlag = game:DefineFastFlag("DebugEnableImpressionsVisualizer", false)

local colors = {
	Color3.new(0.941176, 0.941176, 0.015686),
	Color3.new(0.890196, 0.058823, 0.058823),
	Color3.new(0.031372, 0.870588, 0.031372),
	Color3.new(0.866666, 0.039215, 0.647058),
	Color3.new(0.035294, 0.631372, 0.866666),
	Color3.new(0.882352, 0.556862, 0.035294),
	Color3.new(0.729411, 0.043137, 0.835294),
}

local v = 1

local _ = {
	None = "None",
	Highlight = "Highlight",
	FadeOut = "FadeOut",
}

local v2 = {
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0,
	BorderMode = Enum.BorderMode.Outline,
	BorderSizePixel = 15,
	ZIndex = 100,
}

local fields = {
	BackgroundTransparency = 0.65,
	BorderSizePixel = 8,
}

local ImpressionsVisualizer = {}
ImpressionsVisualizer.__index = ImpressionsVisualizer

local function getTaggedInstances(tag)
	local guiObjectsByAttribute = {}
	local instances = CollectionService:GetTagged(tag)
	for _, guiObject in ipairs(instances) do
		local attribute = guiObject:GetAttribute(Constants.ItemIndex)
		if attribute and guiObject:IsA("GuiObject") then
			guiObjectsByAttribute[attribute] = guiObject
		end
	end

	return guiObjectsByAttribute
end

function ImpressionsVisualizer.new(impressionsTag, customKeyMapper)
	local self = {
		impressionsTag = impressionsTag,
		highlightedInstances = {},
		originalInstances = {},
		highlightColor = colors[v],
		customKeyMapper = customKeyMapper or function(p)
			return p
		end,
	}
	setmetatable(self, ImpressionsVisualizer)

	if defineFastFlag then
		v += 1
		if v > #colors then
			v %= #colors
		end

		if impressionsTag then
			local renderSteppedConnection
			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				if self then
					self:_step(dt)
				elseif renderSteppedConnection then
					renderSteppedConnection:Disconnect()
				end
			end)
			self.renderConnection = renderSteppedConnection
		end
	end

	return self
end

function ImpressionsVisualizer:destroy()
	if self.renderConnection then
		self.renderConnection:Disconnect()
	end
end

function ImpressionsVisualizer:_startHighlightState(key, highlightState, p, fields, doLerp)
	local highlightedInstance = self.highlightedInstances[key]
	if highlightedInstance == nil then
		self.highlightedInstances[key] = {
			highlightState = highlightState,
			currentFields = {},
		}
		highlightedInstance = self.highlightedInstances[key]
	else
		highlightedInstance.highlightState = highlightState
	end

	highlightedInstance.totalDuration = p
	highlightedInstance.duration = p
	highlightedInstance.doLerp = doLerp
	if doLerp then
		local startFields = {}
		local targetFields = {}
		for k, field in pairs(fields) do
			startFields[k] = highlightedInstance.currentFields[k]
			targetFields[k] = field
		end
		highlightedInstance.startFields = startFields
		highlightedInstance.targetFields = targetFields
	else
		highlightedInstance.startFields = nil
		highlightedInstance.targetFields = nil
		for k, field in pairs(fields) do
			highlightedInstance.currentFields[k] = field
		end
	end

	self.highlightedInstances[key] = highlightedInstance
end

function ImpressionsVisualizer:_step(dt)
	assert(self.impressionsTag, "impressionsTag is nil")

	for k, highlightedInstance in pairs(self.highlightedInstances) do
		if
			highlightedInstance.doLerp
			and highlightedInstance.duration ~= nil
			and highlightedInstance.totalDuration ~= nil
		then
			assert(highlightedInstance.startFields, "startFields is nil")
			assert(highlightedInstance.targetFields, "targetFields is nil")
			if highlightedInstance.duration <= 0 then
				highlightedInstance.doLerp = nil
				highlightedInstance.duration = nil
				for k2, targetField in pairs(highlightedInstance.targetFields) do
					highlightedInstance.currentFields[k2] = targetField
				end
			else
				local value = (highlightedInstance.totalDuration - highlightedInstance.duration)
					/ highlightedInstance.totalDuration
				value = math.clamp(value, 0, 1)
				for k2, targetField in pairs(highlightedInstance.targetFields) do
					local startField = highlightedInstance.startFields[k2]
					local currentField = startField + (targetField - startField) * value

					highlightedInstance.currentFields[k2] = currentField
				end
			end
		end

		if highlightedInstance.highlightState == "Highlight" then
			assert(highlightedInstance.duration ~= nil, "duration is nil")
			if highlightedInstance.duration <= 0 then
				self:_startHighlightState(k, "FadeOut", 2.5, fields, true)
			end
		end

		if highlightedInstance.duration then
			highlightedInstance.duration -= dt
		end
	end

	local taggedInstances = getTaggedInstances(self.impressionsTag)
	for k, taggedInstance in pairs(taggedInstances) do
		if taggedInstance == nil then
			continue
		end

		if self.originalInstances[taggedInstance] == nil then
			self.originalInstances[taggedInstance] = {}
			for k2, _ in pairs(v2) do
				self.originalInstances[taggedInstance][k2] = taggedInstance[k2]
			end
		end

		local customKeyMapper = self.customKeyMapper(k)
		local highlightedInstance = self.highlightedInstances[customKeyMapper]
		if highlightedInstance == nil then
			highlightedInstance = {
				highlightState = "None",
				currentFields = {},
			}

			assert(self.originalInstances[taggedInstance], "self.originalInstances[instance] is nil")
			for k2, currentField in pairs(self.originalInstances[taggedInstance]) do
				highlightedInstance.currentFields[k2] = currentField
			end

			self.highlightedInstances[customKeyMapper] = highlightedInstance
		end

		assert(highlightedInstance ~= nil, "stateData is nil")
		if highlightedInstance.currentFields then
			for k2, currentField in pairs(highlightedInstance.currentFields) do
				taggedInstance[k2] = currentField
			end
		end
	end
end

function ImpressionsVisualizer:_highlightImpression(customKeyMapper)
	if
		self.highlightedInstances[customKeyMapper] ~= nil
		and self.highlightedInstances[customKeyMapper].highlightState ~= "None"
	then
		return
	end

	local joined = Cryo.Dictionary.join(v2, {
		BackgroundColor3 = self.highlightColor,
		BorderColor3 = self.highlightColor,
	})
	self:_startHighlightState(customKeyMapper, "Highlight", 1, joined, false)
end

function ImpressionsVisualizer:_clearImpression(customKeyMapper)
	self.highlightedInstances[customKeyMapper] = nil
end

function ImpressionsVisualizer:onSendImpressions(list)
	if not defineFastFlag then
		return
	end

	if not self.impressionsTag or list == nil or #list <= 0 then
		return
	end

	for _, item in ipairs(list) do
		local customKeyMapper = self.customKeyMapper(item)
		self:_highlightImpression(customKeyMapper)
	end
end

function ImpressionsVisualizer:onClearImpressions(list)
	if not defineFastFlag then
		return
	end

	if not self.impressionsTag or list == nil or #list <= 0 then
		return
	end

	for _, item in ipairs(list) do
		local customKeyMapper = self.customKeyMapper(item)
		self:_clearImpression(customKeyMapper)
	end
end

function ImpressionsVisualizer:onClearAllImpressions()
	if not defineFastFlag then
		return
	end

	if not self.impressionsTag then
		return
	end

	for k, originalInstance in pairs(self.originalInstances) do
		for k2, v in pairs(originalInstance) do
			k[k2] = v
		end
	end

	self.highlightedInstances = {}
	self.originalInstances = {}
end

function ImpressionsVisualizer:setCustomKeyMapper(customKeyMapper)
	self.customKeyMapper = customKeyMapper or function(p)
		return p
	end
end

function ImpressionsVisualizer:setImpressionsTag(impressionsTag)
	self.impressionsTag = impressionsTag
end

return ImpressionsVisualizer