-- QC-BLACK BEGIN
do
    local prefix = "bash ~/.local/share/qcazy-black-1/control "
    hl.on("hyprland.start", function() hl.exec_cmd(prefix .. "start") end)
    hl.config({
        general = {
            gaps_in = 5, gaps_out = 11, border_size = 1,
            col = {active_border="rgba(f0f0f0ce)", inactive_border="rgba(41414199)"}
        },
        decoration = {rounding=16, blur={enabled=true,size=5,passes=2}}
    })
    hl.curve("qcEase", {type="bezier", points={{0.18,0.87},{0.28,1}}})
    hl.animation({leaf="windowsIn",enabled=true,speed=3.0,bezier="qcEase",style="popin 91%"})
    hl.animation({leaf="windowsOut",enabled=true,speed=2.1,bezier="qcEase",style="popin 94%"})
    hl.animation({leaf="workspaces",enabled=true,speed=3.2,bezier="qcEase",style="slide"})
    for key, action in pairs({A="drawer",Z="focus",space="find",I="island",Return="term"}) do
        hl.bind("SUPER + "..key,hl.dsp.exec_cmd(prefix..action))
    end
    hl.bind("SUPER + SHIFT + Z",hl.dsp.exec_cmd(prefix.."zen"))
end
-- QC-BLACK END
