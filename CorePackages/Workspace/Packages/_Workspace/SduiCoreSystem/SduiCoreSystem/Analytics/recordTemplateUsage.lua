local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiUsageRecorder = require(SduiCoreSystem.Analytics.SduiUsageRecorder)

local function unwrapOneofProp(p) -- 2 equivalent calls inferred from this helper
	if p and p.oneof_prop and p.oneof_prop.value then
		return p.oneof_prop.value
	end
	return p
end

local recordV2ActionPropDefinition

local function unwrapInnerActionConfig(value) -- 2 equivalent calls inferred from this helper
	if typeof(value) ~= "table" then
		return nil
	end
	local kind = value.kind
	if typeof(kind) == "table" and typeof(kind.value) == "table" then
		return kind.value
	end

	if typeof(value.action_type) == "string" then
		return value
	end
	return nil
end

local function recordV2ActionConfig(p: string, p2)
	if typeof(p2) ~= "table" then
		return
	end
	local action_type = p2.action_type
	if typeof(action_type) ~= "string" then
		return
	end
	local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
	local mappedActionType = ProtoVariableMapper.mapActionTypeToLua(action_type)
	if not mappedActionType then
		return
	end
	if SduiUsageRecorder.isTypeSamplingEnabled() then
		SduiUsageRecorder.recordActionType(p, "v2", mappedActionType)
	end

	local action_params = p2.action_params
	if typeof(action_params) ~= "table" then
		return
	end
	local paramSamplingEnabled = SduiUsageRecorder.isParamSamplingEnabled()
	for k, action_param in action_params do
		if typeof(k) == "string" and paramSamplingEnabled then
			SduiUsageRecorder.recordActionParam(p, "v2", mappedActionType, k)
		end
		local unwrappedOneofProp = unwrapOneofProp(action_param) -- inferred equivalent call
		local descriptor = unwrappedOneofProp and unwrappedOneofProp.descriptor
		if descriptor and descriptor.name == "ActionProp" then
			recordV2ActionPropDefinition(p, unwrappedOneofProp)
		end
	end
end

function recordV2ActionPropDefinition(p, unwrappedOneofProp)
	local kind = unwrappedOneofProp and unwrappedOneofProp.kind
	local value = kind and kind.value
	if not value then
		return
	end

	if kind.type == "conditional" then
		local options = value.options
		if typeof(options) ~= "table" then
			return
		end
		for _, option in options do
			local unwrapped = unwrapInnerActionConfig(option and option.kind and option.kind.value) -- inferred equivalent call
			if unwrapped then
				recordV2ActionConfig(p, unwrapped)
			end
		end
		return
	end
	local unwrapped = unwrapInnerActionConfig(value) -- inferred equivalent call
	if unwrapped then
		recordV2ActionConfig(p, unwrapped)
	end
end

local function recordTemplateUsage(p: string, p2)
	if not p2 then
		return
	end
	local typeSamplingEnabled = SduiUsageRecorder.isTypeSamplingEnabled()
	local paramSamplingEnabled = SduiUsageRecorder.isParamSamplingEnabled()
	if not typeSamplingEnabled and not paramSamplingEnabled then
		return
	end

	local value = p2.kind and p2.kind.value
	if not value then
		return
	end

	local component_type = value.shared and value.shared.component_type
	if not component_type then
		return
	end
	local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
	local mapped = ProtoVariableMapper.mapUiComponentTypeToLua(component_type)
	if not mapped then
		return
	end

	if typeSamplingEnabled then
		SduiUsageRecorder.recordComponentType(p, "v2", mapped)
	end

	local props = value.props
	if not props then
		return
	end

	for k, v in props do
		if typeof(k) ~= "string" then
			continue
		end
		if paramSamplingEnabled then
			SduiUsageRecorder.recordProp(p, "v2", mapped, k)
		end
		local unwrappedOneofProp = unwrapOneofProp(v) -- inferred equivalent call
		local descriptor = unwrappedOneofProp and unwrappedOneofProp.descriptor
		if descriptor and descriptor.name == "ActionProp" then
			recordV2ActionPropDefinition(p, unwrappedOneofProp)
		end
	end
end

return recordTemplateUsage