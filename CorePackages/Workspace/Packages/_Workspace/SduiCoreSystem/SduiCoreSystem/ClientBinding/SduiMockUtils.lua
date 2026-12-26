local function createLiteralKind(value)
	return { type = "literal", value = value }
end

local function createBindingPathKind(path: string)
	return { type = "binding_path", value = path }
end

local function createStructValue(value)
	local typeName = typeof(value)
	if value == nil then
		return { kind = { type = "null_value", value = 0 } }
	elseif typeName == "string" then
		return { kind = { type = "string_value", value = value } }
	elseif typeName == "number" then
		return { kind = { type = "number_value", value = value } }
	elseif typeName == "boolean" then
		return { kind = { type = "bool_value", value = value } }
	elseif typeName ~= "table" then
		error(`createStructValue cannot represent a {typeName}`)
	end

	if next(value) == nil or value[1] ~= nil then
		local values = {}
		for k, value2 in value do
			values[k] = createStructValue(value2)
		end
		return { kind = { type = "list_value", value = { values = values } } }
	end

	local fields = {}
	for k, value2 in value do
		fields[k] = createStructValue(value2)
	end
	return { kind = { type = "struct_value", value = { fields = fields } } }
end

local function createMockStruct(items)
	local fields = {}
	for k, item in items do
		fields[k] = createStructValue(item)
	end
	return { fields = fields }
end

local function createLiteralProp(value, name: string)
	return {
		kind = { type = "literal", value = value },
		descriptor = { name = name, fullName = name },
	}
end

local function createTokenProp(value, name: string)
	return {
		kind = { type = "token", value = value },
		descriptor = { name = name, fullName = name },
	}
end

local function createBindingPathProp(path: string, name: string)
	return {
		kind = { type = "binding_path", value = path },
		descriptor = { name = name, fullName = name },
	}
end

local function createMockInlineComponent(component_type: string, props)
	return {
		kind = {
			value = {
				props = props,
				shared = { component_type = component_type },
			},
		},
	}
end

local function createMockInputForNestedComponent(kind: string, value)
	if kind == "literal" then
		return {
			kind = {
				type = "literal",
				value = { kind = { value = value } },
			},
		}
	elseif kind == "translation" then
		return {
			kind = {
				type = "translation",
				value = value,
			},
		}
	end
	return {
		kind = {
			type = "binding_path",
			value = value,
		},
	}
end

local function createMockNestedComponentConditionalOption(condition, roblox_component, inputs)
	return {
		condition = condition,
		kind = {
			type = "literal",
			value = {
				roblox_component = roblox_component,
				inputs = inputs,
			},
		},
	}
end

local function createMockConditionalPropValue(options, name)
	return {
		kind = {
			type = "conditional",
			value = { options = options },
		},
		descriptor = {
			fullName = name,
			name = name,
		},
	}
end

local function createMockComparisonConditionOption(op: string, field: string, value, kind)
	return {
		condition = {
			kind = {
				type = "comparison",
				value = {
					op = op,
					field = field,
					kind = { value = value },
				},
			},
		},
		kind = kind,
	}
end

local function createMockIsNullConditionOption(field: string, kind)
	return {
		condition = {
			kind = {
				type = "is_null",
				value = { field = field },
			},
		},
		kind = kind,
	}
end

local function createMockIsNotNullConditionOption(field: string, kind)
	return {
		condition = {
			kind = {
				type = "is_not_null",
				value = { field = field },
			},
		},
		kind = kind,
	}
end

local function createMockIsEmptyConditionOption(field: string, kind)
	return {
		condition = {
			kind = {
				type = "is_empty",
				value = { field = field },
			},
		},
		kind = kind,
	}
end

local function createMockIsNotEmptyConditionOption(field: string, kind)
	return {
		condition = {
			kind = {
				type = "is_not_empty",
				value = { field = field },
			},
		},
		kind = kind,
	}
end

local function createMockContainsConditionOption(field: string, kind: string, value: string, kind2)
	return {
		condition = {
			kind = {
				type = "contains",
				value = {
					field = field,
					kind = {
						type = kind,
						value = value,
					},
				},
			},
		},
		kind = kind2,
	}
end

local function createMockAndConditionOption(conditions, kind)
	return {
		condition = {
			kind = {
				type = "and_condition",
				value = { conditions = conditions },
			},
		},
		kind = kind,
	}
end

local function createMockOrConditionOption(conditions, kind)
	return {
		condition = {
			kind = {
				type = "or_condition",
				value = { conditions = conditions },
			},
		},
		kind = kind,
	}
end

local function createMockConditionalOptions(options)
	return { options = options }
end

return {
	createLiteralKind = createLiteralKind,
	createBindingPathKind = createBindingPathKind,
	createStructValue = createStructValue,
	createMockStruct = createMockStruct,
	createLiteralProp = createLiteralProp,
	createBindingPathProp = createBindingPathProp,
	createTokenProp = createTokenProp,
	createMockInlineComponent = createMockInlineComponent,
	createMockInputForNestedComponent = createMockInputForNestedComponent,
	createMockConditionalPropValue = createMockConditionalPropValue,
	createMockConditionalOptions = createMockConditionalOptions,
	createMockComparisonConditionOption = createMockComparisonConditionOption,
	createMockIsNullConditionOption = createMockIsNullConditionOption,
	createMockIsNotNullConditionOption = createMockIsNotNullConditionOption,
	createMockIsEmptyConditionOption = createMockIsEmptyConditionOption,
	createMockIsNotEmptyConditionOption = createMockIsNotEmptyConditionOption,
	createMockContainsConditionOption = createMockContainsConditionOption,
	createMockAndConditionOption = createMockAndConditionOption,
	createMockOrConditionOption = createMockOrConditionOption,
	createMockNestedComponentConditionalOption = createMockNestedComponentConditionalOption,
}