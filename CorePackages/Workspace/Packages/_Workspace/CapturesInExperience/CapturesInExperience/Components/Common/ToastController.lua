local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactOtter = require(parent2.ReactOtter)
local Foundation = require(parent2.Foundation)

local Toast = Foundation.Toast
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant

local ToastWithIconAction = require(script.Parent.ToastWithIconAction)

local options = {
	dampingRatio = 1,
	frequency = 3,
}

local udim = UDim.new(0, 296)

local function ToastController(props)
	local state, setState = React.useState(false)

	local callback = React.useCallback(function()
		if not state then
			props.onDismissed()
		end
	end, { state, props.onDismissed })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(-200, callback)

	local callback2 = React.useCallback(function()
		setState(false)
		fn(ReactOtter.spring(-200, options))
	end, { fn })

	React.useEffect(function()
		if props.show then
			setState(true)
			fn(ReactOtter.spring(20, options))
		else
			callback2()
		end
	end, { props.show, fn, callback2 })

	React.useEffect(function()
		if props.show and props.duration > 0 then
			local thread = task.delay(props.duration, function()
				callback2()
			end)
			return function()
				task.cancel(thread)
			end
		end
		return nil
	end, { props.show, props.duration, callback2 })

	local onAction = props.onAction
	local actions = React.useMemo(function()
		if not props.actionText then
			return nil
		end
		return {
			{
				text = props.actionText,
				onActivated = function()
					if onAction then
						onAction()
					end
					callback2()
				end,
				variant = ButtonVariant.Emphasis,
			},
		}
	end, { props.actionText, onAction, callback2 })

	local iconAction = props.iconAction

	local position = animatedBinding:map(function(yOffset)
		return UDim2.new(0.5, 0, 0, yOffset)
	end)

	return React.createElement(View, {
		tag = "size-full-0 auto-y col align-x-center anchor-top-center",
		Position = position,
	}, {
		Toast = if iconAction and actions
			then React.createElement(ToastWithIconAction, {
				title = props.title,
				text = props.text,
				icon = props.icon,
				actionText = actions[1].text,
				onAction = actions[1].onActivated,
				iconActionIcon = iconAction.icon,
				onIconAction = function()
					iconAction.onActivated()
					callback2()
				end,
				width = udim,
			})
			else React.createElement(Toast, {
				title = props.title,
				text = props.text,
				icon = props.icon,
				actions = actions,
				width = udim,
			}),
	})
end

return ToastController