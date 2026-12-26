return function(p)
	local functions = {}

	function functions.account(p2: string)
		return p.fromString("auth:v1/" .. p2 .. "/account")
	end

	function functions.connect(p2: string)
		return p.fromString("auth:v1/" .. p2 .. "/connect")
	end

	function functions.disconnect(p2: string)
		return p.fromString("auth:v1/" .. p2 .. "/disconnect")
	end

	function functions.login(p2: string)
		return p.fromString("auth:v1/" .. p2 .. "/login")
	end

	function functions.signup(p2: string)
		return p.fromString("auth:v1/" .. p2 .. "/signup")
	end

	return functions
end