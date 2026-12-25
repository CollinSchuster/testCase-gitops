ENV ?= dev

.PHONY: help up image deploy promote load dashboard lint down
help: ## List the targets
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/'
up: ## Create the cluster and its add-ons
	scripts/up.sh
image: ## Build the app and load it into the cluster
	scripts/load-image.sh
deploy: ## Deploy one environment, e.g. make deploy ENV=staging
	scripts/deploy.sh $(ENV)
promote: ## Copy an image tag onward, e.g. make promote FROM=dev TO=staging
	scripts/promote.sh $(FROM) $(TO)
load: ## Send test traffic for 5 minutes, e.g. make load ENV=prod
	scripts/load.sh $(ENV)
dashboard: ## Open the reliability dashboard at http://localhost:3000 (Ctrl-C to stop)
	kubectl --context kind-gitops -n monitoring port-forward svc/grafana 3000:80
lint: ## Check the chart with every environment's settings
	@for e in dev staging prod; do helm lint --quiet --strict charts/shortener -f envs/$$e/values.yaml -f envs/$$e/image.yaml || exit 1; done
down: ## Delete the cluster and everything in it
	kind delete cluster --name gitops
