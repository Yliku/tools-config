<?php

return (new PhpCsFixer\Config())
    // 改为空格缩进时，将 "\t" 改为 "    "，并将 VS Code 的 editor.insertSpaces 改为 true。
    ->setIndent("\t")
    ->setRules(array_replace(
        require __DIR__ . '/laravel-pint-preset.php',
        [
            'braces_position' => [  // 类/方法 和 左大括号在同一行
                'classes_opening_brace' => 'same_line',
                'functions_opening_brace' => 'same_line',
            ],
            'single_import_per_statement' => false,     // false: 允许一条 use 导入多个类 的紧凑写法
            'concat_space' => ['spacing' => 'one'],     // 字符串拼接运算符时，运算符两侧保持一个空格；默认会删除字符串拼接运算符两侧的空格
            'fully_qualified_strict_types' => false,    // 决定是否将完整命名空间转换为 use 导入语句，以及是否移除已有完整命名空间的前缀
            // 默认值 true 时，$note = new \App\Models\Surrogate(); 会被格式化成 use App\Models\Surrogates\Surrogate;  $note = new Surrogate();
            'indentation_type' => true,                 // true: 检查并统一缩进类型，默认使用空格
            'statement_indentation' => true,            // 控制 PHP 语句的缩进层级
            'array_indentation' => true,                // 专门控制数组内部元素的缩进
            'control_structure_braces' => false,        // 不再主动要求控制结构(if)必须使用大括号，支持单行写法
        ],
    ))
    ->setRiskyAllowed(true)
    ->setUsingCache(false);
