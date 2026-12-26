local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local ResolverTypes = require(script.Parent.ResolverTypes)
local transformJsonLeafFirst = require(script.Parent.transformJsonLeafFirst)
local Types = require(GenericAbuseReporting.BeduiV2.Types)

local function getByPath(p, text: string)
	local parts = string.split(text, ".")
	local v = p

	for _, part in ipairs(parts) do
		if type(v) ~= "table" or v == nil then
			return nil
		end

		v = v[part]
		if v == nil then
			return nil
		end
	end

	return v
end

local function isTruthy(condition): boolean -- 1 equivalent call inferred from this helper
	return condition ~= nil and condition ~= false and condition ~= ""
end

local v = {
	["$attribute"] = {
		is = function(value): boolean
			return type(value) == "table" and value["$attribute"] ~= nil and type(value["$attribute"]) == "string"
		end,
		resolve = function(p, p2)
			return getByPath(p2.attribute, p["$attribute"])
		end,
	},
	["$resource"] = {
		is = function(value): boolean
			return type(value) == "table" and value["$resource"] ~= nil and type(value["$resource"]) == "string"
		end,
		resolve = function(p, p2)
			local resource = p2.resources[p["$resource"]]
			return if resource then resource.value else nil
		end,
	},
	["$switch"] = {
		is = function(value): boolean
			return type(value) == "table" and value["$switch"] ~= nil and type(value["$switch"]) == "table"
		end,
		resolve = function(p, _)
			for _, v in ipairs(p["$switch"]) do
				if type(v) == "string" then
					return v
				elseif type(v) == "table" and v.condition and isTruthy(v.condition) then -- inferred equivalent call
					return v.value
				end
			end

			return nil
		end,
	},
	["$store"] = {
		is = function(value): boolean
			return type(value) == "table" and value["$store"] ~= nil and type(value["$store"]) == "string"
		end,
		resolve = function(p, p2)
			return getByPath(p2.store, p["$store"])
		end,
	},
}

local function resolveConfig(p, p2) -- 2 equivalent calls inferred from this helper
	local function replacerFn(p)
		if type(p) == "table" then
			if v["$attribute"].is(p) then
				return v["$attribute"].resolve(p, p2)
			elseif v["$resource"].is(p) then
				return v["$resource"].resolve(p, p2)
			elseif v["$switch"].is(p) then
				return v["$switch"].resolve(p, p2)
			elseif v["$store"].is(p) then
				return v["$store"].resolve(p, p2)
			end
		end
		return p
	end

	local config = transformJsonLeafFirst(p, replacerFn)

	return config
end

local function resolveArConfig(p, p2)
	local config = resolveConfig(p.resources, { -- inferred equivalent call
		attribute = p.attributes,
		resources = {},
		store = p2.store,
	})
	return resolveConfig(p, { -- inferred equivalent call
		attribute = p.attributes,
		resources = config,
		store = p2.store,
	})
end

return {
	resolveArConfig = resolveArConfig,
	resolveConfig = resolveConfig,
}