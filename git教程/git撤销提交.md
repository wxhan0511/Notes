### 1. 查看当前分支和提交记录

git status

git branch --show-current

git log --oneline -5

找到需要撤销的提交 ID，例如 `abc1234`。

### 2. 撤销该提交并推送

```
git revert abc1234
git push
```

如果要撤销的就是当前最新提交，也可以：

```
git revert HEADgit push
```

**注意：这会撤销该提交里的全部改动。** 如果那次提交只包含“超时改为 10 秒”，撤销后就恢复为 250 ms；如果还包含其他修改，那些也会被撤销。

如果发生冲突，解决后执行：

```
git add <解决冲突的文件>git revert --continuegit push
```

你之前的 `.53` 是 **detach**
