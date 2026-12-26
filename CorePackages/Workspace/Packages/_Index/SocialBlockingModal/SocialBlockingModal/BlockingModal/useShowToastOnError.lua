local SocialBlockingModal = script:FindFirstAncestor("SocialBlockingModal")
local parent = SocialBlockingModal.Parent

local React = require(parent.React)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local _ = {
	BLOCK_TARGET_ALREADY_BLOCKED_ERROR = 1,
	USER_BLOCKING_LIMIT_REACHED_API_ERROR = 2,
	UNBLOCK_TARGET_NOT_BLOCKED_ERROR = 4,
	PARENT_BLOCKED_TARGET_USER_ERROR = 14,
}

local function useShowToastOnError()
	local dispatch = useDispatch()
	local localization = useLocalization({
		somethingIsWrongToast = "Feature.Toast.NetworkingError.SomethingIsWrong",
		blockLimitReachedToast = "Feature.Profile.Message.BlockError",
		blocktargetAlreadyBlockedToast = "Feature.Friends.Error.TargetAlreadyBlockedError",
	})

	return React.useCallback(function(p)
		local body = p and p.Body and tonumber(p.Body) or nil

		if body == 1 then
			dispatch(setCurrentToastMessage({
				toastMessage = localization.blocktargetAlreadyBlockedToast,
				isLocalized = true,
			}))
		elseif body == 2 then
			dispatch(setCurrentToastMessage({
				toastMessage = localization.blockLimitReachedToast,
				isLocalized = true,
			}))
		else
			dispatch(setCurrentToastMessage({
				toastMessage = localization.somethingIsWrongToast,
				isLocalized = true,
			}))
		end
	end, { dispatch, localization })
end

return useShowToastOnError