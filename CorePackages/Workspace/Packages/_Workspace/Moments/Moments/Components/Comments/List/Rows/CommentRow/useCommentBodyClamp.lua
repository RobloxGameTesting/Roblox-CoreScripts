local RunService = game:GetService("RunService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local escapeRichText = require(Moments.Utils.escapeRichText)
local truncateCommentText = require(script.Parent.truncateCommentText)

local isPointInGuiObjectBounds = Foundation.Utility.isPointInGuiObjectBounds
local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization

local options = {
	showMore = "Feature.Moments.Action.CommentShowMore",
	showLess = "Feature.Moments.Action.CommentShowLess",
}

local function useCommentBodyClamp(text: string, flag: boolean)
	local tokens = useTokens()
	local localization = useLocalization(options)
	local showMore = localization.showMore
	local showLess = localization.showLess
	local result = React.useMemo(function()
		local muted = tokens.Color.Content.Muted
		local function label(p: string): string -- 2 equivalent calls inferred from this helper
			local escapedRichText = escapeRichText(p)
			return `<font color="#{muted.Color3:ToHex()}" transparency="{muted.Transparency}"><b>{escapedRichText}</b></font>`
		end
		return {
			showMoreSuffix = `… {label(showMore)}`, -- inferred equivalent call
			showLess = label(showLess), -- inferred equivalent call
		}
	end, { tokens, showMore, showLess })
	local showMoreSuffix = result.showMoreSuffix

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local state, setState = React.useState(nil)

	local collapsedText
	if state ~= nil and state.text == text and state.suffix == showMoreSuffix then
		collapsedText = state.collapsedText
	end

	local isTruncatable = collapsedText ~= nil

	local bodyText
	if collapsedText == nil then
		bodyText = escapeRichText(text)
	elseif flag then
		bodyText = `{escapeRichText((string.gsub(text, "%s+$", "")))} {result.showLess}`
	else
		bodyText = collapsedText
	end

	local current = {
		text = text,
		suffix = showMoreSuffix,
		clampedBodyText = if flag and isTruncatable then nil else bodyText,
	}
	local ref5 = React.useRef(current)
	ref5.current = current

	local callback = React.useCallback(function()
		local current = ref2.current

		if current == nil or not current:IsDescendantOf(game) or current.AbsoluteSize.X <= 0 then
			return
		end
		local function measure(text: string) -- 1 equivalent call inferred from this helper
			current.Text = text
			return current.TextBounds.Y
		end

		local current2 = measure("M\nM\nM") + 1 -- inferred equivalent call
		local refCurrent = ref5.current
		local current3 = `{current.AbsoluteSize.X}|{current2}|{refCurrent.suffix}|{refCurrent.text}`
		if current3 ~= ref3.current then
			ref3.current = current3
			ref4.current = current2
			setState({
				text = refCurrent.text,
				suffix = refCurrent.suffix,
				collapsedText = truncateCommentText(refCurrent.text, refCurrent.suffix, current2, measure),
			})
		end

		current.Text = "M\nM\nM"
	end, {})

	local ref6 = React.useRef(false)
	local callback2 = React.useCallback(function()
		if ref6.current then
			return
		end
		ref6.current = true
		RunService.Heartbeat:Once(function()
			ref6.current = false
			local current = ref.current
			local refCurrent = ref4.current

			if
				current ~= nil
				and refCurrent ~= nil
				and current.Text == ref5.current.clampedBodyText
				and refCurrent < current.TextBounds.Y
			then
				ref3.current = nil
			end
			callback()
		end)
	end, { callback })

	local onBodyAbsoluteSizeChanged = React.useCallback(function(_)
		callback2()
	end, { callback2 })

	React.useEffect(function()
		local current = ref2.current
		if current == nil then
			return nil
		end
		local ancestryChangedConnection = current.AncestryChanged:Connect(function()
			if current:IsDescendantOf(game) then
				callback2()
			end
		end)
		return function()
			ancestryChangedConnection:Disconnect()
		end
	end, { callback2 })

	React.useLayoutEffect(function()
		callback()
	end, { callback, text, showMoreSuffix })

	local containsPoint = React.useCallback(function(vector2: Vector2)
		return isPointInGuiObjectBounds(ref.current, vector2)
	end, {})

	return {
		bodyText = bodyText,
		bodyRef = ref,
		measureRef = ref2,
		onBodyAbsoluteSizeChanged = onBodyAbsoluteSizeChanged,
		isTruncatable = isTruncatable,
		containsPoint = containsPoint,
	}
end

return useCommentBodyClamp