local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local FFlagMomentsCommentTranslation = require(Moments.Flags.FFlagMomentsCommentTranslation)
local CommentRowTypes = require(script.Parent.Parent.CommentRowTypes)

local options = {
	duration = 0.15,
	easingStyle = Enum.EasingStyle.Quad,
}

local function useCommentBodyTranslationFade(commentId: string, translationState, style)
	if not FFlagMomentsCommentTranslation then
		return style
	end

	local ref = React.useRef(nil)

	local callback = React.useCallback(function(x: number)
		local current = ref.current
		if x >= 1 and current ~= nil then
			current((ReactOtter.ease(0, options)))
		end
	end, {})
	local fade, current = ReactOtter.useAnimatedBinding(0, callback)
	ref.current = current

	local ref2 = React.useRef({ commentId = commentId, translationState = translationState })
	React.useLayoutEffect(function()
		local refCurrent = ref2.current
		ref2.current = { commentId = commentId, translationState = translationState }
		if refCurrent.commentId ~= commentId then
			current((ReactOtter.instant(0)))
		elseif
			refCurrent.translationState ~= nil
			and translationState ~= nil
			and refCurrent.translationState ~= translationState
		then
			current((ReactOtter.instant(1)))
		end
	end, { commentId, translationState })

	return React.useMemo(function()
		return React.joinBindings({ style = style, fade = fade }):map(function(value)
			local style = value.style
			local transparency = style.Transparency or 0
			return {
				Color3 = style.Color3,
				Transparency = transparency + (1 - transparency) * value.fade,
			}
		end)
	end, { style, fade })
end

return useCommentBodyTranslationFade