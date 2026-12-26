local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize

local Types = require(AmpV2Wizard.Types)

local function formatValue(detail) -- 1 equivalent call inferred from this helper
	if type(detail) == "table" then
		local success, result = pcall(function()
			return HttpService:JSONEncode(detail)
		end)
		return if success then result else tostring(detail)
	end
	return tostring(detail)
end

local function formatDetails(details): string
	if details == nil then
		return "(no details)"
	end

	local keys = {}
	for key in details do
		table.insert(keys, key)
	end
	if #keys == 0 then
		return "(no details)"
	end
	table.sort(keys)

	local texts = {}
	for _, key in keys do
		table.insert(texts, `{key}: {formatValue(details[key])}`) -- inferred equivalent call
	end
	return table.concat(texts, "\n")
end

local function sortedOutcomes(transitions) -- 1 equivalent call inferred from this helper
	local keys = {}
	if transitions ~= nil then
		for key in transitions do
			table.insert(keys, key)
		end
		table.sort(keys)
	end
	return keys
end

local function UnknownNodeDebugView(props)
	local report = props.report
	local result = sortedOutcomes(props.transitions) -- inferred equivalent call

	local actions = React.useMemo(function()
		local result2 = {}
		for k, item in result do
			local transition = props.transitions[item]
			table.insert(result2, {
				text = `{item} ({transition.kind})`,
				variant = if k == 1 then ButtonVariant.Emphasis else ButtonVariant.Standard,
				onActivated = function()
					if report ~= nil then
						report(item)
					end
				end,
			})
		end
		return result2
	end, { table.concat(result, ","), props.transitions, report })

	return React.createElement(Dialog.Root, { size = DialogSize.Medium }, {
		Title = React.createElement(Dialog.Title, {
			text = `Unrenderable node: {props.nodeType}`,
		}),
		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Details = React.createElement(Dialog.Text, {
				Text = formatDetails(props.details),
				LayoutOrder = 1,
			}),
			NoOutcomes = if #result == 0
				then React.createElement(Dialog.Text, {
					Text = "(no outcomes declared)",
					LayoutOrder = 2,
				})
				else nil,
		}),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = actions,
		}),
	})
end

return UnknownNodeDebugView