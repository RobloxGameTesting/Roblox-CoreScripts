local Constants = require(script.Constants)
local Enums = require(script.Enums)
local Stores = require(script.Stores)

local CreationFlowScreen = require(script.Components.CreationFlowScreen)

local CreationFlowState = require(script.Enums.CreationFlowState)
local CreationFlowLocalization = require(script.Enums.CreationFlowLocalization)
local DialogType = require(script.Enums.DialogType)
local DragHandle = require(script.Enums.DragHandle)
local makePostMetadata = require(script.Utils.makePostMetadata)

local publishMomentWithUpload = require(script.Upload.publishMomentWithUpload)
local isTextFiltered = require(script.Moderation.isTextFiltered)

local function beginCreationFlow(p: string)
	require(script.Analytics.beginCreationFlow)(p)
end

local function publishMomentWithTags(p, p2, p3: string, p4: string?, p5: number?, flag: boolean?, callback)
	return require(script.Upload.publishMomentWithTags)(
		p,
		p2,
		p3,
		p4,
		p5,
		flag,
		callback
	)
end

local function resetCreationFlow(p)
	return require(script.resetCreationFlow)(p)
end

local function registerAnalyticsListener(callback)
	return require(script.Analytics.hostAnalyticsListener).register(callback)
end

return {
	Constants = Constants,
	Enums = Enums,
	CreationFlowLocalization = CreationFlowLocalization,
	Stores = Stores,
	CreationFlowScreen = CreationFlowScreen,
	publishMomentWithUpload = publishMomentWithUpload,
	beginCreationFlow = beginCreationFlow,
	publishMomentWithTags = publishMomentWithTags,
	registerAnalyticsListener = registerAnalyticsListener,
	resetCreationFlow = resetCreationFlow,
	isTextFiltered = isTextFiltered,
	makePostMetadata = makePostMetadata,
	["jest.config"] = script["jest.config"],
}