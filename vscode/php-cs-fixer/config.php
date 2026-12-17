<?php

return (new PhpCsFixer\Config())
    // 改为空格缩进时，将 "\t" 改为 "    "，并将 VS Code 的 editor.insertSpaces 改为 true。
    ->setIndent("\t")
    ->setRules(array_replace(
        require __DIR__ . '/laravel-pint-preset.php',
        [
            // 自动整理顺序
            'ordered_imports' => false,     // use 的顺序
            'ordered_interfaces' => false,  // implements 接口顺序
            'ordered_traits' => false,      // 类内部的 Trait 顺序

            'braces_position' => [          // 类/方法 和 左大括号在同一行
                'classes_opening_brace' => 'same_line',
                'functions_opening_brace' => 'same_line',
            ],
            'single_import_per_statement' => false,     // false: 允许一条 use 导入多个类 的紧凑写法
            'fully_qualified_strict_types' => false,    // 决定是否将完整命名空间转换为 use 导入语句，以及是否移除已有完整命名空间的前缀
            // 默认值 true 时，$note = new \App\Models\Surrogate(); 会被格式化成 use App\Models\Surrogates\Surrogate;  $note = new Surrogate();
            'control_structure_braces' => false,        // 不再主动要求控制结构(if)必须使用大括号，支持单行写法
            'concat_space' => ['spacing' => 'one'],     // 字符串拼接运算符时，运算符两侧保持一个空格；默认会删除字符串拼接运算符两侧的空格

            // 缩进控制
            'indentation_type' => true,                 // true: 检查并统一缩进类型，默认使用空格
            'statement_indentation' => true,            // 控制 PHP 语句的缩进层级
            'array_indentation' => true,                // 专门控制数组内部元素的缩进

            // 自动填充空行
            'class_attributes_separation' => [          // 类的属性之间是否隔开
                'elements' => [
                    'const' => 'none',      // const之间不强制空行， one代表隔开一行空行
                    'method' => 'one',
                    'property' => 'none',   // 属性之间不强制空行
                ],
            ],
            'blank_line_before_statement' => [  
                'statements' => [],         // 取消 return 前面的空行  
            ],
        ],
    ))
    ->setRiskyAllowed(true)
    ->setUsingCache(false);
