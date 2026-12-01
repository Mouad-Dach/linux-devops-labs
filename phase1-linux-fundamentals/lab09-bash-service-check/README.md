# Lab 09 - Bash: service check script (levels 1 and 2)

## Objectif / Objective
FR: Ecrire un premier script de supervision : verifier un service systemd, le relancer s'il est arrete, et verifier que la relance a reussi.
EN: Write a first monitoring script: check a systemd service, restart it if it is down, and verify that the restart worked.

## Environnement / Environment
- VM1: ubuntu-server-1, service teste : myservice (Lab 03)
- Script : check_service.sh (dans ce dossier)

## Niveau 1 - Bases / Basics

    #!/bin/bash
    NOM="Mouad"
    echo "Bonjour $NOM"

- #!/bin/bash (shebang) : indique avec quel programme executer le fichier
- NOM="Mouad" : variable, sans espace autour du =
- $NOM : donne la valeur de la variable
- chmod +x : ajoute le droit d'execution. Sans lui, ./script donne "Permission denied" ; bash script marche sans ce droit
- Piege : NOM = "Mouad" (avec espaces) donne "NOM: command not found", car bash cherche une commande appelee NOM

## Niveau 2 - Decisions / Decisions

Logique ecrite d'abord en francais :
1. Je regarde si le service est actif.
2. Si oui, je l'ecris et c'est fini.
3. Sinon, je le relance.
4. Apres la relance, je reverifie son etat (je ne suppose pas que ca a marche).
5. Actif : "restart succeeded". Sinon : "restart FAILED".

Code de sortie :

    systemctl is-active --quiet myservice; echo $?    # 0 (actif)
    sudo systemctl stop myservice
    systemctl is-active --quiet myservice; echo $?    # 3 (arrete)

- 0 = reussi (vrai pour un if), tout autre nombre = pas reussi
- $? donne le code de la DERNIERE commande lancee. Un echo a la fin d'un script reussit toujours, donc $? y donnerait 0 meme si le test a echoue
- --quiet : n'affiche rien, renvoie seulement le code
- bash -n script : verifie la syntaxe sans rien executer

## Tests des trois branches

| Cas | Resultat |
|---|---|
| Service actif | myservice is running |
| Service arrete | is down, trying to restart it, puis restart succeeded |
| Service inexistant (fauxservice) | Failed to start ... Unit not found, puis restart FAILED |

## Erreurs rencontrees / Mistakes made
- --quiest au lieu de --quiet : systemctl a repondu "unrecognized option", donc un code different de 0. Le if est passe dans le else et le script a affiche "arrete" alors que le service tournait. Un if ne voit que "0 ou pas 0" : il ne sait pas si le service est arrete ou si la commande est mal ecrite. Lire d'abord l'erreur affichee au-dessus du resultat
- echomyservice au lieu de echo "myservice" : espace oublie, donc "command not found"

## Limites connues / Known limits
- Le script ne distingue pas un service arrete d'un service qui n'existe pas (is-active renvoie un code different de 0 dans les deux cas). A corriger au niveau 4 avec un test d'existence
- sudo dans un script demande un mot de passe. Ca a marche ici car l'authentification sudo etait encore valide ; un script lance par cron (sans terminal) echouerait. A traiter au niveau planification

## Ce que j'ai appris / What I learned
FR: Un script est une suite de commandes connues. Un if teste un code de sortie (0 = vrai). Un script teste seulement le cas qui marche n'est pas teste : il faut tester toutes les branches, et ecrire sa prediction avant de lancer.

EN: A script is a sequence of commands I already know. An if tests an exit code (0 = true). A script tested only on the happy path is not tested: every branch must be run, and the prediction written before running.
