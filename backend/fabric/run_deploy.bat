@echo off
wsl --cd ~ bash -c "cd /home/jeevan/fabric/fabric-samples/test-network && bash deploy_all.sh 2>&1 | tee /tmp/deploy_output.log; echo EXIT_CODE:$?"
