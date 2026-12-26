local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UserInputService = game:GetService("UserInputService")

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local FIntAppChatSearchFadeMilliseconds = require(AppChat.Flags.FIntAppChatSearchFadeMilliseconds)

local function useChatLandingSearchFade(flag: boolean)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local motion, fn = Motion.useMotion({ progress = if flag then 1 else 0 })
	local isSearchLayerRendered, setIsSearchLayerRendered = React.useState(flag)
	local isDefaultLayerRendered, setIsDefaultLayerRendered = React.useState(not flag)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if flag or not isSearchLayerRendered then
			return
		end
		local function releaseIfInsideSearchLayer(textBox) -- 1 equivalent call inferred from this helper
			local current = ref.current
			if current ~= nil and textBox ~= nil and textBox:IsDescendantOf(current) then
				textBox:ReleaseFocus()
			end
		end
		releaseIfInsideSearchLayer(UserInputService:GetFocusedTextBox()) -- inferred equivalent call
		local textBoxFocusedConnection = UserInputService.TextBoxFocused:Connect(releaseIfInsideSearchLayer)
		return function()
			textBoxFocusedConnection:Disconnect()
		end
	end, { flag, isSearchLayerRendered })

	React.useEffect(function()
		local flag2 = false
		if flag then
			setIsSearchLayerRendered(true)
		else
			setIsDefaultLayerRendered(true)
		end
		fn(
			Motion.createState({ progress = if flag then 1 else 0 }, {
				default = Motion.transition({
					duration = if reducedMotion then 0 else FIntAppChatSearchFadeMilliseconds / 1000,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}),
			{
				onAnimationComplete = function(p)
					if flag2 or p ~= true then
						return
					end
					if flag then
						setIsDefaultLayerRendered(false)
					else
						setIsSearchLayerRendered(false)
					end
				end,
			}
		)
		return function()
			flag2 = true
		end
	end, { fn, flag, reducedMotion })

	return {
		fadeProgress = motion.progress,
		isSearchLayerRendered = isSearchLayerRendered,
		isDefaultLayerRendered = isDefaultLayerRendered,
		searchLayerRef = ref,
	}
end

return useChatLandingSearchFade