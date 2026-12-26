local Package = script.Parent.Parent.Parent

local PublishService = game:GetService("PublishService")

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

game:DefineFastFlag("UGCValidateEmoteAttributes", false)

local EmoteAnimationAttributesAccurate = {}

local EmoteIsUGCAttributeName = Constants.EmoteIsUGCAttributeName
local EmoteMaxPartTranslationAttributeName = Constants.EmoteMaxPartTranslationAttributeName

local function toFiniteNumber(attribute) -- 2 equivalent calls inferred from this helper
	if typeof(attribute) == "number" and attribute > -math.huge and attribute < math.huge then
		return attribute
	end
	return nil
end

EmoteAnimationAttributesAccurate.categories = { ValidationEnums.UploadCategory.EMOTE_ANIMATION }
EmoteAnimationAttributesAccurate.requiredData = {}
EmoteAnimationAttributesAccurate.conditionalData = { ValidationEnums.SharedDataMember.curveAnimations }
function EmoteAnimationAttributesAccurate.fflag()
	return game:GetFastFlag("UGCValidateEmoteAttributes") and game:GetEngineFeature("EngineTagEmoteMaxPartTranslation")
end
EmoteAnimationAttributesAccurate.expectedFailures = {}
EmoteAnimationAttributesAccurate.prereqTests = {}

function EmoteAnimationAttributesAccurate.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		if curveAnimation:GetAttribute(EmoteIsUGCAttributeName) ~= true then
			call:fail(ErrorSourceStrings.Keys.EmoteAnimation_InvalidUGCAttribute)
			return
		end
		local taggedTranslation = toFiniteNumber(curveAnimation:GetAttribute(EmoteMaxPartTranslationAttributeName)) -- inferred equivalent call
		if taggedTranslation == nil then
			call:fail(ErrorSourceStrings.Keys.EmoteAnimation_InvalidMaxPartTranslationAttribute)
			return
		end

		local curveAnimationClone = curveAnimation:Clone()
		PublishService:TagEmoteAnimation(curveAnimationClone)
		local calculatedTranslation = toFiniteNumber(curveAnimationClone:GetAttribute(EmoteMaxPartTranslationAttributeName)) -- inferred equivalent call
		curveAnimationClone:Destroy()

		if calculatedTranslation == nil then
			call:fail(ErrorSourceStrings.Keys.EmoteAnimation_MaxPartTranslationCalcFailed)
			return
		end

		if math.abs(taggedTranslation - calculatedTranslation) > 0.00001 then
			call:fail(ErrorSourceStrings.Keys.EmoteAnimation_MaxPartTranslationMismatch, {
				taggedTranslation = tostring(taggedTranslation),
				calculatedTranslation = tostring(calculatedTranslation),
			})
			return
		end
	end
end

return EmoteAnimationAttributesAccurate