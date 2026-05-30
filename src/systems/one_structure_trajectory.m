function X = one_structure_trajectory(sys, cfg)
%ONE_STRUCTURE_TRAJECTORY Generate one nominal structure trajectory.

[~, ok, traj] = structure_step(sys, zeros(sys.q, 1), 0, cfg, true);
if ok && ~isempty(traj)
    X = traj.X;
else
    X = sys.chart.toState(zeros(sys.q, 1))';
end
end
