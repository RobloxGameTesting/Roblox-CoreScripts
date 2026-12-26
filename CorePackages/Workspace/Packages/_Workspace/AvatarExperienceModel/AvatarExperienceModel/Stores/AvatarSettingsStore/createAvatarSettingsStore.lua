local AvatarExperienceModel = script:FindFirstAncestor("AvatarExperienceModel")
local parent = AvatarExperienceModel.Parent

local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local function createDefaultScalesRules()
	return {
		height = {
			min = 0.9,
			max = 1.05,
			increment = 0.01,
		},
		width = {
			min = 0.7,
			max = 1,
			increment = 0.01,
		},
		head = {
			min = 0.95,
			max = 1,
			increment = 0.01,
		},
		proportion = {
			min = 0,
			max = 1,
			increment = 0.01,
		},
		bodyType = { min = 0, max = 1, increment = 0.01 },
	}
end

local function createDefaultAccessoryRefinementTypes() -- 2 equivalent calls inferred from this helper
	return {
		Enum.AssetType.Hat.Value,
		Enum.AssetType.FaceAccessory.Value,
	}
end

local function createDefaultAdjustmentLimitRule(p: number, p2: number, p3: number)
	return {
		position = {
			xPosition = p,
			yPosition = p,
			zPosition = p,
		},
		rotation = {
			xRotation = p2,
			yRotation = p2,
			zRotation = p2,
		},
		scale = {
			xScale = p3,
			yScale = p3,
			zScale = p3,
		},
	}
end

local function createDefaultAccessoryRefinementLowerBounds() -- 2 equivalent calls inferred from this helper
	return {
		hat = createDefaultAdjustmentLimitRule(-0.25, -30, 0.8),
		faceAccessory = createDefaultAdjustmentLimitRule(-0.25, -30, 0.8),
	}
end

local function createDefaultAccessoryRefinementUpperBounds() -- 2 equivalent calls inferred from this helper
	return {
		hat = createDefaultAdjustmentLimitRule(0.25, 30, 1.2),
		faceAccessory = createDefaultAdjustmentLimitRule(0.25, 30, 1.2),
	}
end

local function createAvatarSettingsStore()
	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(0)
	local signal3, fn3 = Signals.createSignal(createDefaultScalesRules())

	local signal4, fn4 = Signals.createSignal(createDefaultAccessoryRefinementTypes()) -- inferred equivalent call

	local signal5, fn5 = Signals.createSignal(createDefaultAccessoryRefinementLowerBounds()) -- inferred equivalent call

	local signal6, fn6 = Signals.createSignal(createDefaultAccessoryRefinementUpperBounds()) -- inferred equivalent call

	local function setAvatarSettings(p: number?, p2, value, p3, p4)
		SignalsExperimental.batch(function()
			fn(true)
			fn2(p)
			fn3(p2)
			fn4(value)
			fn5(p3)
			fn6(p4)
		end)
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn(false)
			fn2(0)
			fn3(createDefaultScalesRules())
			fn4(createDefaultAccessoryRefinementTypes()) -- inferred equivalent call
			fn5(createDefaultAccessoryRefinementLowerBounds()) -- inferred equivalent call
			fn6(createDefaultAccessoryRefinementUpperBounds()) -- inferred equivalent call
		end)
	end

	return {
		getObtainedAvatarRules = signal,
		getMinDeltaBodyColorDifference = signal2,
		getScalesRules = signal3,
		getAccessoryRefinementTypes = signal4,
		getAccessoryRefinementLowerBounds = signal5,
		getAccessoryRefinementUpperBounds = signal6,
		setAvatarSettings = setAvatarSettings,
		reset = reset,
	}
end

return createAvatarSettingsStore