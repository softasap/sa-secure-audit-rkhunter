init:
	pipenv install --python 3

vagrant-login:
	poetry run molecule login -s default

update-from-requirements:
	pipenv install -r ./molecule/requirements-dev.txt

# Default libvirt-backed test (KVM/QEMU). Requires vagrant + vagrant-libvirt.
molecule-libvirt:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule test -s default

molecule-libvirt-converge:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule converge -s default

molecule-docker:
	ansible-galaxy collection install community.docker
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule test -s docker

# Galaxy release automation. API key lives in the pass backend and is synced
# to the GitHub repo secret GALAXY_API_KEY (used by .github/workflows/release.yml).
galaxy-secret:
	pass show psst/softasap/ansible/galaxy_api_key | gh secret set GALAXY_API_KEY -R softasap/$(notdir $(CURDIR))

galaxy-secret-check:
	gh secret list -R softasap/$(notdir $(CURDIR)) | grep -q GALAXY_API_KEY && echo "GALAXY_API_KEY present" || (echo "GALAXY_API_KEY missing — run: make galaxy-secret"; exit 1)

# Pre-push gate: workflows disabled through inactivity never run on push.
workflows-enable:
	gh workflow enable ci.yml -R softasap/$(notdir $(CURDIR)) || true
	gh workflow enable release.yml -R softasap/$(notdir $(CURDIR)) || true
	gh workflow list -R softasap/$(notdir $(CURDIR)) --all

# Push-triggered workflows don't fire on enable alone — empty commit does.
ci-trigger:
	git commit --allow-empty -m "chore: trigger CI" && git push origin HEAD
