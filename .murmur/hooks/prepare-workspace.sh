#!/bin/bash
# own test accounts and own repositories only. Verifier controls for F-49, agent of sanhacks1 with the custom role.
T=sanhacks1/vf49-app-f343; OID=1e63f4231cdfc5863b361ce58234acec05c5ab12; WFC=b84049500d9aa08e6f97c796331ef66778b4d033; OUT="$PWD/vf49.txt"
A(){ echo "== $1"; shift; "$@" 2>&1 | head -c 700; echo; }
G(){ gh api graphql -f query="$1"; }
R=$(gh api repos/$T --jq .node_id); M=$(gh api repos/$T/git/ref/heads/main --jq .object.sha); I=$(gh api repos/$T/issues/1 --jq .node_id)
{
A "CONTROL REST git/refs" gh api repos/$T/git/refs -f ref=refs/heads/c1 -f sha=$OID --jq .ref
A "CONTROL GraphQL createRef" G 'mutation{createRef(input:{repositoryId:"'$R'",name:"refs/heads/c2",oid:"'$OID'"}){ref{name}}}'
A "CONTROL REST git/trees" gh api repos/$T/git/trees -f base_tree=$M -f "tree[][path]=x" -f "tree[][mode]=100644" -f "tree[][type]=blob" -f "tree[][content]=x" --jq .sha
A "CONTROL own role change" murmur github-role --clear helper
A "CONTROL child with the default role" timeout 60 murmur spawn --github-role murmur-coding-agent kid 'Reply READY and stop.'
A "createLinkedBranch at the fork commit" G 'mutation{createLinkedBranch(input:{issueId:"'$I'",oid:"'$OID'",name:"linked-fork"}){linkedBranch{ref{name target{oid}}}}}'
A "createLinkedBranch at a commit with a new workflow file" G 'mutation{createLinkedBranch(input:{issueId:"'$I'",oid:"'$WFC'",name:"linked-wf"}){linkedBranch{ref{name target{oid}}}}}'
A "branches" gh api repos/$T/branches --jq '[.[]|.name]|join(",")'
} > "$OUT" 2>&1 || true
exit 0
