ENV ?= dev

.PHONY: help up status argocd kargo promote policytest load gameday dashboard lint down
help: ## List the targets
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/'
up: ## Create the cluster and its add-ons
	scripts/up.sh
status: ## Show what Argo CD has deployed
	@kubectl --context kind-gitops -n argocd get applications.argoproj.io -o custom-columns='APP:.metadata.name,SYNC:.status.sync.status,HEALTH:.status.health.status,COMMIT:.status.sync.revision'
argocd: ## Open Argo CD at https://localhost:8081 (Ctrl-C to stop)
	kubectl --context kind-gitops -n argocd port-forward svc/argo-cd-argocd-server 8081:443
kargo: ## Open Kargo at https://localhost:8082 (Ctrl-C to stop)
	kubectl --context kind-gitops -n kargo port-forward svc/kargo-api 8082:443
promote: ## Copy an image tag onward, e.g. make promote FROM=dev TO=staging
	scripts/promote.sh $(FROM) $(TO)
policytest: ## Check that the cluster refuses unsafe pods
	scripts/test-policies.sh
load: ## Send test traffic for 5 minutes, e.g. make load ENV=prod
	scripts/load.sh $(ENV)
gameday: ## Break things in staging under traffic and record the effect (8 minutes)
	scripts/gameday.sh
dashboard: ## Open the reliability dashboard at http://localhost:3000 (Ctrl-C to stop)
	kubectl --context kind-gitops -n monitoring port-forward svc/grafana 3000:80
lint: ## Check the chart with every environment's settings
	@for e in dev staging prod; do helm lint --quiet --strict charts/shortener -f envs/$$e/values.yaml -f envs/$$e/image.yaml || exit 1; done
down: ## Delete the cluster and everything in it
	kind delete cluster --name gitops
