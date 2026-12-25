# Compatibilité des anciens scripts de construction.
require_relative '../tools/pose_compiler'
CompiledPose.run(ARGV) if $PROGRAM_NAME==__FILE__
