local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local AppPage = require(parent.RobloxAppEnums).AppPage
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local images = require(parent.UIBlox).App.ImageSet.Images
local FFlagMomentsBlockingModalInOverlay = require(parent.SharedFlags).FFlagMomentsBlockingModalInOverlay

local function useOpenBlockingModal(p)
	local dispatch = useDispatch()
	local callback = React.useCallback(function(data)
		p.push(AppPage.BlockingModal, {
			navProps = {
				userId = data.userId,
				onBlockConfirmed = data.onBlockConfirmed,
				onBlockFailed = data.onBlockFailed,
				openReportUser = data.openReportUser,

				presentInOverlay = if FFlagMomentsBlockingModalInOverlay then true else nil,
				onBlockSuccess = function()
					dispatch(setCurrentToastMessage({
						toastMessage = "Feature.Profile.Action.UserBlocked",
						toastIcon = images["icons/actions/block"],
					}))
					if data.onBlockSucceeded ~= nil then
						data.onBlockSucceeded()
					end
				end,
			},
		})
	end, { p, dispatch })
	return if p ~= nil then callback else nil
end

return useOpenBlockingModal