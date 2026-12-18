如果最新的 commit **还没推送**，只是想撤销提交、**保留所有代码修改**，在对应仓库执行：

```
git reset --soft HEAD~1
```

修改会保留在暂存区。用 `git status` 可以确认。

```
git reset --mixed HEAD~1
```

这会撤销最新一次 commit，清空暂存区，**保留工作区文件内容不变**。原提交和原暂存区中的修改会变成未暂存修改；新添加的文件会变成未跟踪文件。

撤销暂存区

```
git restore --staged .
```
