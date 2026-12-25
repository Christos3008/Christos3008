-- Shakes the camera: Shake.add(strength). 1 is a meteor, 0.1 a hard hit.
local RunService = game:GetService("RunService")
local State = require(script.Parent.State)

local Shake = {}
local strength = 0

function Shake.add(amount)
	if State.profile and not State.profile.settings.lowDetail then
		strength = math.min(1.2, math.max(strength, amount))
	end
end

function Shake.start()
	RunService:BindToRenderStep("Shake", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if strength > 0.01 then
			strength *= math.exp(-4 * dt)
			local clock = os.clock() * 28
			local x, y = math.noise(clock, 1.5), math.noise(clock, 9.5)
			workspace.CurrentCamera.CFrame *= CFrame.Angles(x * strength * 0.06, y * strength * 0.06, x * y * strength * 0.08)
		end
	end)
end

return Shake
