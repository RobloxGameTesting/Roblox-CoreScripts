local Package = script.Parent.Parent.Parent

local Otter = require(Package.Otter)
local Roact = require(Package.Roact)
local Cryo = require(Package.Cryo)
local t = require(Package.t)

local intersection = t.intersection(
	t.strictInterface({
		animatedValues = t.table,

		mapValuesToProps = t.callback,

		springOptions = t.optional(t.table),

		onComplete = t.optional(t.callback),

		regularProps = t.table,

		[Roact.Children] = t.optional(t.table),
	}),
	function(p)
		if p[Roact.Children] ~= nil and p.regularProps[Roact.Children] ~= nil then
			return
				false,
				"Children must be specified in one place, but the [Roact.Children] key was found in both props and props.regularProps on SpringAnimatedItem."
		end

		return true
	end
)

local SpringAnimatedItem = {}

function SpringAnimatedItem.wrap(p)
	local extended = Roact.PureComponent:extend(string.format("SpringAnimatedItem(%s)", tostring(p)))

	extended.defaultProps = { regularProps = {} }

	function extended:init()
		self.ref = self.props.regularProps[Roact.Ref] or Roact.createRef()

		function self.applyAnimatedValues(p)
			local current = self.ref.current
			if current == nil then
				return
			end

			local mapValuesToProps = self.props.mapValuesToProps

			local mappedValues = mapValuesToProps(p)
			for k, mappedValue in pairs(mappedValues) do
				current[k] = mappedValue
			end
		end

		function self.onComplete()
			if self.props.onComplete then
				self.props.onComplete()
			end
		end

		self.motor = nil
	end

	function extended:didMount()
		local animatedValues = self.props.animatedValues

		self.applyAnimatedValues(animatedValues)

		self.motor = Otter.createGroupMotor(animatedValues)
		self.motor:onStep(function(p)
			self.applyAnimatedValues(p)
		end)
		self.motor:onComplete(self.onComplete)
		self.motor:start()
	end

	function extended:willUpdate(p)
		if self.props.regularProps[Roact.Ref] ~= p.regularProps[Roact.Ref] and p.regularProps[Roact.Ref] ~= nil then
			self.ref = p.regularProps[Roact.Ref]
		end
	end

	function extended:render()
		assert(intersection(self.props))

		local regularProps = self.props.regularProps
		local joined = Cryo.Dictionary.join(regularProps, {
			[Roact.Ref] = self.ref,
			[Roact.Children] = self.props[Roact.Children],
		})

		return Roact.createElement(p, joined)
	end

	function extended:didUpdate(p)
		if self.props.animatedValues ~= p.animatedValues then
			local goal = {}
			local flag = false
			for k, animatedValue in pairs(self.props.animatedValues) do
				local springOptions = self.props.springOptions
				goal[k] = Otter.spring(animatedValue, springOptions)
				if animatedValue ~= p.animatedValues[k] then
					flag = true
				end
			end
			if flag then
				self.motor:setGoal(goal)
			end
		end
	end

	function extended:willUnmount()
		if self.motor then
			self.motor:destroy()
			self.motor = nil
		end
	end

	return extended
end

SpringAnimatedItem.AnimatedFrame = SpringAnimatedItem.wrap("Frame")
SpringAnimatedItem.AnimatedScrollingFrame = SpringAnimatedItem.wrap("ScrollingFrame")
SpringAnimatedItem.AnimatedImageLabel = SpringAnimatedItem.wrap("ImageLabel")
SpringAnimatedItem.AnimatedTextButton = SpringAnimatedItem.wrap("TextButton")
SpringAnimatedItem.AnimatedUIScale = SpringAnimatedItem.wrap("UIScale")

return SpringAnimatedItem