# A set: one change in several repositories

A **set** is the PRs of one change, one PR in each repository. One lander
lands the whole set, and reads it as one change.

A PR of the set is **landable** when its checks pass, its merge policy is met,
and it works with the released versions of the other repositories: what their
users run now, or the default branch where nothing is released. So the product
still works when only the first PR of the set is in.

1. **Order the set.** The side that offers something lands first, then the
   side that uses it. The removal of the old way is a later landing of its
   own, when no released version uses it. A change that cannot work with the
   released versions goes to the user before anything lands.
2. **Do steps 3 to 5 of the landing in each repository**, with its own checks
   and policy. A repository that does not land once follows its Definition of
   done, and joins only the wait and the order. Test each branch with the
   released versions of the others, then all branches together. Each PR links
   the others and gives the order.
3. **Wait until every PR is landable.** Until then nothing lands. When one
   needs the go, the whole set waits for it. Ask once, with every PR and the
   order. One go covers the set.
4. **Merge in the order**, each by step 7 of the landing, or by its Definition
   of done. After each merge, wait for the CI of that default branch, or run
   its checks there when it has no CI, and for its deploy when the next side
   needs it. When one fails, stop there, and tell the user what is in and what
   is not.
