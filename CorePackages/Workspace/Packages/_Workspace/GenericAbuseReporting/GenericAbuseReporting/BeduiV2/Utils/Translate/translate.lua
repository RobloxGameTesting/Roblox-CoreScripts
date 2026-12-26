local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local SharedFlags = require(parent.SharedFlags)

local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName

local defineFastFlag = game:DefineFastFlag("AbuseReportLinkIconNonBreakingSpace", false)
local FFlagAbuseReportTranslateColorWrapper = require(GenericAbuseReporting.Flags.FFlagAbuseReportTranslateColorWrapper)
local FFlagUpdateTranslateInReportRevamp = SharedFlags.FFlagUpdateTranslateInReportRevamp
local text = defineFastFlag and " " or " "

local function mergeTranslationParams(value, params)
	if type(value) == "string" then
		return value
	end

	local params2 = {}
	if value.params then
		for k, param in pairs(value.params) do
			params2[k] = param
		end
	end
	for k, param in pairs(params) do
		params2[k] = param
	end
	return {
		["$translate"] = value["$translate"],
		params = params2,
		wrappers = value.wrappers,
	}
end

local function getWrappedText(wrapper, text2: string)
	local pattern = "{" .. wrapper.type .. "Start}"
	local pattern2 = "{" .. wrapper.type .. "End}"

	if wrapper.type == "link" then
		if text2:find(pattern) == nil or text2:find(pattern2) == nil then
			return text2, nil
		end
		local text3 = string.gsub(
			text2,
			`{pattern}(.-){pattern2}`,
			"%1" .. text .. getIconRichText(IconName.ArrowUpRightFromSquare)
		)
		return text3, wrapper
	elseif wrapper.type == "strong" then
		local text3 = string.gsub(text2, pattern, "<b>")
		text3 = string.gsub(text3, pattern2, "</b>")
		return text3, nil
	end
	warn("Unknown wrapper type: " .. tostring(wrapper.type))
	return text2, nil
end

local function getWrappedTextByKey(text2: string, wrapper, text3: string, p: string?, flag: boolean?)
	local text4 = string.gsub(text2, "%p", "%%%0")
	local pattern = "{" .. text4 .. "Start}"
	local pattern2 = "{" .. text4 .. "End}"

	if wrapper.type == "link" then
		if text3:find(pattern) == nil or text3:find(pattern2) == nil then
			return text3, nil
		end

		local text5 = flag and "<u>%1</u>" or "%1"
		local replacement = text5 .. text .. getIconRichText(IconName.ArrowUpRightFromSquare)
		if wrapper.variant == "link" and p then
			replacement = `<font color="{p}">{replacement}</font>`
		end
		local text6 = string.gsub(text3, `{pattern}(.-){pattern2}`, replacement)
		return text6, wrapper
	elseif wrapper.type == "strong" then
		local text5 = string.gsub(text3, pattern, "<b>")
		text5 = string.gsub(text5, pattern2, "</b>")
		return text5, nil
	end
	return text3, nil
end

local text2 = FFlagAbuseReportTranslateColorWrapper and "[%w_%.%-]+" or "%w+"
local text3 = "{" .. text2 .. "Start}"
local text4 = "{" .. text2 .. "End}"

local function stripWrapperTags(text: string) -- 2 equivalent calls inferred from this helper
	local text5 = text:gsub(text3 .. "(.-)(" .. text4 .. ")", "%1")
	text5 = text5:gsub(text3, "")
	text5 = text5:gsub(text4, "")
	return text5
end

local translateIntoString

local function resolveParams(p, params)
	if params == nil then
		return nil
	end

	local result = {}
	for k, param in pairs(params) do
		if type(param) == "string" then
			result[k] = param
		else
			result[k] = translateIntoString(p, param)
		end
	end
	return result
end

local function translateIntoRichTextString(byTranslate, value, p: string?, flag: boolean?)
	if value == nil then
		return "", nil
	end

	if type(value) == "string" then
		return value, nil
	end

	if type(value) ~= "table" then
		return tostring(value), nil
	end

	local translate = value["$translate"]
	if not translate or type(translate) ~= "string" then
		return "", nil
	end

	local params = value.params
	local params2
	if FFlagUpdateTranslateInReportRevamp then
		params2 = resolveParams(byTranslate, params)
	end
	local v = byTranslate[translate] or translate
	local v2

	if FFlagUpdateTranslateInReportRevamp and params2 ~= nil then
		v = v:gsub("{(.-)}", params2)
	elseif params ~= nil then
		v = v:gsub("{(.-)}", params)
	end

	if FFlagAbuseReportTranslateColorWrapper then
		if value.wrappers then
			for k, wrapper in pairs(value.wrappers) do
				local v3
				v, v3 = getWrappedTextByKey(k, wrapper, v, p, flag)

				if v3 ~= nil and v2 == nil then
					v2 = v3
				end
			end
		end

		return stripWrapperTags(v), v2 -- inferred equivalent call
	elseif value.wrappers then
		for _, wrapper in pairs(value.wrappers) do
			local v3
			v, v3 = getWrappedText(wrapper, v)

			if v3 ~= nil and v2 == nil then
				v2 = v3
			end
		end
	end

	return v, v2
end

translateIntoString = function(byTranslate, param)
	if param == nil then
		return ""
	elseif type(param) == "string" then
		return param
	end

	local translate = param["$translate"]
	local params = param.params
	local params2
	if FFlagUpdateTranslateInReportRevamp then
		params2 = resolveParams(byTranslate, params)
	end

	local v = byTranslate[translate] or translate

	if FFlagUpdateTranslateInReportRevamp and params2 ~= nil then
		v = v:gsub("{(.-)}", params2)
	elseif params ~= nil then
		v = v:gsub("{(.-)}", params)
	end

	return stripWrapperTags(v) -- inferred equivalent call
end

return {
	mergeTranslationParams = mergeTranslationParams,
	translateIntoString = translateIntoString,
	translateIntoRichTextString = translateIntoRichTextString,
}